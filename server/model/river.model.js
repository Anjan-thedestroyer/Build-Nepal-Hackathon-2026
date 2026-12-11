import mongoose from "mongoose";

const RiverSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true
    },
    bufferDistance: {
        type: Number,
        default: 20 // meters
    },
    geometry: {
        type: {
            type: String,
            enum: ["LineString"],
            required: true
        },
        coordinates: {
            type: [[[Number]]],
            required: true
        }
    }
});

RiverSchema.index({ geometry: "2dsphere" });

export default mongoose.model("River", RiverSchema);