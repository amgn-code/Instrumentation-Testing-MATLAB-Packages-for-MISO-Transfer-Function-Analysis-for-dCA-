function score = scoreBroadbandRecording(recording, analysis, fs, smoothingKernel, bandEdgesHz, isPrimary)
    % Compare both pathways and estimators on one shared Welch grid.
    crop = recording(1:analysis.recordSamples, :);
    crop = crop - mean(crop, 1);
    spectra = tfa.welchSpectra(crop, analysis.window, analysis.overlapSamples, fs, smoothingKernel);

    sisoMap = tfa.sisoResponse(spectra.mapCbv, spectra.mapPower, eps);
    sisoCo2 = tfa.sisoResponse(spectra.co2Cbv, spectra.co2Power, eps);
    miso = tfa.fitMiso(spectra, eps);
    responses = cat(3, [sisoMap, sisoCo2], miso);
    target = analysis.target;
    pairedBins = all(isfinite(responses), 3);
    responses(repmat(~pairedBins, 1, 1, 2)) = NaN;

    % Circular subtraction returns the shortest signed angular difference.
    phaseDifference = angle(responses .* conj(target));
    gain = abs(responses);
    gainError = abs(gain - abs(target));
    phaseError = abs(rad2deg(phaseDifference));

    score.gain = gain(analysis.keep, :, :);
    score.phaseDeg = rad2deg(angle(target(analysis.keep, :)) ...
        + phaseDifference(analysis.keep, :, :));
    score.gainError = gainError(analysis.keep, :, :);
    score.phaseError = phaseError(analysis.keep, :, :);
    bandCount = size(analysis.bandBins, 2);
    score.bandGainError = NaN(bandCount, 2, 2);
    score.bandPhaseError = NaN(bandCount, 2, 2);
    for bandIndex = 1:bandCount
        bins = analysis.bandBins(:, bandIndex);
        score.bandGainError(bandIndex, :, :) = mean(gainError(bins, :, :), 1, "omitnan");
        score.bandPhaseError(bandIndex, :, :) = mean(phaseError(bins, :, :), 1, "omitnan");
    end

    if isPrimary
        coherences = tfa.outputCoherences(spectra, eps, miso);
        % Columns: ordinary and partial MAP, ordinary and partial CO2, multiple.
        outputCoherence = [coherences.ordinaryMap, coherences.partialMap, ...
            coherences.ordinaryCo2, coherences.partialCo2, coherences.multiple];
        score.outputCoherence = outputCoherence(analysis.keep, :);

        windowSamples = numel(analysis.window);
        impulseBandHz = bandEdgesHz([1 end]).';
        score.impulse = NaN(windowSamples, 2, 2);
        for method = 1:2
            for pathway = 1:2
                response = tfa.impulseResponse(responses(:, pathway, method), ...
                    fs, windowSamples, impulseBandHz);
                score.impulse(:, pathway, method) = response.response;
            end
        end
    end
    [score.inputCoherence, score.inputPhaseDeg] = tfa.bandInputCoupling(spectra, bandEdgesHz);
    power = [spectra.mapPower, spectra.co2Power, spectra.cbvPower];
    score.psd = power(analysis.keep, :);
end
