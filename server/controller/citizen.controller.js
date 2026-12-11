import { UserModel } from "../model/user.model.js";
import { LalpurjaModel } from "../model/lalpurja.model.js";
import { getLandFromChain } from "../helper/web3service.js";
import { extractPdfText, parseCadastralData } from "../utils/pdfScanner.js";
import fs from "fs";
import { CitizenshipModel } from "../model/citizenship.model.js";


export const getMyLands = async (req, res) => {
 try {
  const userId = req.user._id;

  const user = await UserModel.findById(userId)
   .populate("citizenship")
   .populate({
    path: "lalpurjas",
    populate: { path: "owners", select: "fullName email" },
   });

  if (!user) {
   return res.status(404).json({ success: false, message: "User not found." });
  }

  const citizenshipHash = user.citizenship?.citizenshipHash;

  const verifiedLands = await Promise.all(
   user.lalpurjas.map(async (land) => {
    try {
     const chainData = await getLandFromChain(land.landId);

     const isOnChainOwner = chainData?.ownerCitizenshipHashes?.includes(
      citizenshipHash
     );

     return {
      ...land.toObject(),
      onChainVerified: Boolean(isOnChainOwner),
      isFrozenOnChain: Boolean(chainData?.isFrozen),
     };
    } catch (err) {
     return {
      ...land.toObject(),
      onChainVerified: false,
      chainError: "Unable to reach blockchain network.",
     };
    }
   })
  );

  return res.status(200).json({
   success: true,
   count: verifiedLands.length,
   citizenshipHash,
   lands: verifiedLands,
  });
 } catch (error) {
  return res.status(500).json({ success: false, message: error.message });
 }
};


export const verifyLalpurjaPdf = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: "PDF document file is required.",
      });
    }

    // Step 1: Extract and parse text from PDF
    // Pass req.file.path directly to parseCadastralData (it calls extractPdfText internally)
    const { rawText, extracted } = await parseCadastralData(req.file.path);

    // Clean up temporary uploaded file after parsing
    if (fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }

    if (!extracted || !extracted.kittaNo) {
      return res.status(400).json({
        success: false,
        message: "Could not detect a valid Kitta Number in the document.",
      });
    }

    // Step 2: Query DB for land record using extracted kittaNo
    const dbLand = await LalpurjaModel.findOne({ kittaNo: extracted.kittaNo });
    if (!dbLand) {
      return res.status(404).json({
        success: false,
        message: `No matching land record found for Kitta Number: ${extracted.kittaNo}`,
        extractedData: extracted,
      });
    }

    // Step 3: Verify against Blockchain primary truth
    const chainLand = await getLandFromChain(dbLand.landId);

    return res.status(200).json({
      success: true,
      message: "Document scanned and verified against blockchain.",
      extractedData: extracted,
      verificationResult: {
        landId: dbLand.landId,
        lalpurjaNo: chainLand?.lalpurjaNo || dbLand.lalpurjaNo,
        kittaNo: dbLand.kittaNo,
        isFrozen: Boolean(chainLand?.isFrozen),
        matchesOnChain: chainLand?.lalpurjaNo === dbLand.lalpurjaNo,
      },
    });
  } catch (error) {
    // Ensure temporary file cleanup on failure
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }
    console.error("Error verifying Lalpurja PDF:", error);
    return res.status(500).json({
      success: false,
      message: error.message || "An error occurred during PDF verification.",
    });
  }
};
export const getLandByCitizenshipNo = async (req, res) => {
  try {
    const { citizenshipNo } = req.body;

    if (!citizenshipNo) {
      return res.status(400).json({
        success: false,
        message: "'citizenshipNo' field is required in request body.",
      });
    }

    const cleanCitizenshipNo = String(citizenshipNo).trim();
    const noHyphenCitizenshipNo = cleanCitizenshipNo.replace(/-/g, "");

    // ------------------------------------------------------------------
    // STEP 1: Find User (handling direct field OR referenced citizenship schema)
    // ------------------------------------------------------------------
    let user = null;

    // A) First, check if citizenship is stored in a separate model/collection
    const citizenshipDoc = await CitizenshipModel.findOne({
      $or: [
        { citizenshipNo: cleanCitizenshipNo },
        { citizenshipNo: noHyphenCitizenshipNo },
        { citizenshipNumber: cleanCitizenshipNo },
        { citizenshipNumber: noHyphenCitizenshipNo },
      ],
    });

    if (citizenshipDoc) {
      user = await UserModel.findOne({ citizenship: citizenshipDoc._id });
    }

    // B) Fallback: Check direct fields inside UserModel if not found via reference
    if (!user) {
      user = await UserModel.findOne({
        $or: [
          { citizenshipNumber: cleanCitizenshipNo },
          { citizenshipNumber: noHyphenCitizenshipNo },
          { "citizenship.citizenshipNo": cleanCitizenshipNo },
          { "citizenship.citizenshipNo": noHyphenCitizenshipNo },
        ],
      });
    }

    // If still no user matched, return 404
    if (!user) {
      return res.status(404).json({
        success: false,
        message: `No user account found matching citizenship number: ${cleanCitizenshipNo}`,
        lands: [],
      });
    }

    // ------------------------------------------------------------------
    // STEP 2: Find Land records where this user is an owner
    // ------------------------------------------------------------------
    // Option A: Query LalpurjaModel where 'owners' array contains user._id
    let dbLands = await LalpurjaModel.find({
      owners: user._id,
    }).populate("owners", "fullName email phoneNumber");

    // Option B: Fallback to user's 'lalpurjas' array if DB uses that reference style
    if ((!dbLands || dbLands.length === 0) && user.lalpurjas && user.lalpurjas.length > 0) {
      dbLands = await LalpurjaModel.find({
        _id: { $in: user.lalpurjas },
      }).populate("owners", "fullName email phoneNumber");
    }

    if (!dbLands || dbLands.length === 0) {
      return res.status(404).json({
        success: false,
        message: `User '${user.fullName || user._id}' found, but has no registered land records.`,
        user: {
          id: user._id,
          fullName: user.fullName,
          email: user.email,
        },
        lands: [],
      });
    }

    // ------------------------------------------------------------------
    // STEP 3: Verify each land against Blockchain primary truth
    // ------------------------------------------------------------------
    const verifiedLands = await Promise.all(
      dbLands.map(async (land) => {
        try {
          const chainData = await getLandFromChain(land.landId);

          const isOnChainOwner =
            chainData?.ownerCitizenshipNumbers?.includes(cleanCitizenshipNo) ||
            chainData?.ownerCitizenshipNumbers?.includes(noHyphenCitizenshipNo) ||
            chainData?.ownerCitizenshipHashes?.includes(cleanCitizenshipNo);

          return {
            ...land.toObject(),
            onChainVerified: Boolean(isOnChainOwner),
            isFrozenOnChain: Boolean(chainData?.isFrozen),
          };
        } catch (err) {
          return {
            ...land.toObject(),
            onChainVerified: false,
            chainError: "Unable to reach blockchain network.",
          };
        }
      })
    );

    // ------------------------------------------------------------------
    // STEP 4: Return Response
    // ------------------------------------------------------------------
    return res.status(200).json({
      success: true,
      citizenshipNo: cleanCitizenshipNo,
      user: {
        id: user._id,
        fullName: user.fullName,
        email: user.email,
      },
      count: verifiedLands.length,
      lands: verifiedLands,
    });
  } catch (error) {
    console.error("Error retrieving land by citizenship number:", error);
    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error.",
    });
  }
};