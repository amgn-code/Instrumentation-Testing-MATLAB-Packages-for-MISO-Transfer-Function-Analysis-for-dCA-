function [mapSignal, co2Signal] = buildInputs(mapIndependent, co2Independent, mapShared, co2Shared, inputSnrDb)
    % buildInputs MAP and CO2 as the sum of their lines plus a white noise floor.
    % The floor is inputSnrDb below each signal's own power. It keeps every frequency non-empty,
    % which the two-input solve needs in bins where one input has no line.
    %
    % Random draws, in order: MAP noise, then CO2 noise.
    mapClean = mapIndependent + mapShared;
    co2Clean = co2Independent + co2Shared;

    mapSignal = mapClean + tfasim.whiteNoise(mapClean, inputSnrDb);
    co2Signal = co2Clean + tfasim.whiteNoise(co2Clean, inputSnrDb);
end
