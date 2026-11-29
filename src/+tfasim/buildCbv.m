function [cbvNoNoise, cbvNoise] = buildCbv(mapSignal, co2Signal, mapToCbv, co2ToCbv, fs, keepSamples, cbvSnrDb)
    % buildCbv CBV as the sum of two pathways, each input passed through its known transfer function.
    % mapToCbv and co2ToCbv are function handles that return the complex response at frequencies in Hz.
    % The transfer function is applied to the padded record; keepSamples then trims the padding.
    %
    % cbvNoNoise is the trimmed CBV without independent noise. cbvNoise is the independent white noise
    % cbvSnrDb below the power of cbvNoNoise, kept separate so a later analysis can rescale it.
    % The recording an estimator sees is cbvNoNoise + cbvNoise.
    %
    % Random draws: one white noise vector, after the two filters (which draw nothing).
    cbvFromMap = tfasim.applyTransferFunction(mapSignal, fs, mapToCbv);
    cbvFromCo2 = tfasim.applyTransferFunction(co2Signal, fs, co2ToCbv);
    cbvClean = cbvFromMap + cbvFromCo2;

    cbvNoNoise = cbvClean(keepSamples);
    cbvNoise = tfasim.whiteNoise(cbvNoNoise, cbvSnrDb);
end
