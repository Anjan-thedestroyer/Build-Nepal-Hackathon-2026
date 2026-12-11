import * as turf from "@turf/turf";
import River from "../model/river.model.js";


export const validateRiverBuffer = async (polygonCoordinates) => {

    const landPolygon = turf.polygon(polygonCoordinates);

    const rivers = await River.find();

    for (const river of rivers) {

        const riverLine = turf.lineString(river.geometry.coordinates);

        const riverBuffer = turf.buffer(
            riverLine,
            river.bufferDistance,
            {
                units: "meters"
            }
        );

        const intersects = turf.booleanIntersects(
            landPolygon,
            riverBuffer
        );

        if (intersects) {
            return {
                valid: false,
                river: river.name,
                message: `Land lies within ${river.bufferDistance}m of ${river.name}.`
            };
        }
    }

    return {
        valid: true
    };
};