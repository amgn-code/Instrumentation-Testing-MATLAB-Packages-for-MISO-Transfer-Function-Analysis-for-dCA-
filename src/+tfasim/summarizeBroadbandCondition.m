function summary = summarizeBroadbandCondition(data, trialCount, frequencyHz, bandBins, ...
        targetImpulse, lagSeconds, isReference)
    % Summarize bin-first primary MAE and realization-level paired differences.
    trials = 1:trialCount;
    gain = data.bandGainError(:, :, :, :, trials);
    phase = data.bandPhaseError(:, :, :, :, trials);
    summary.frequencyHz = frequencyHz;
    summary.gainMAE = mean(data.gainError(:, :, :, trials), 4, "omitnan");
    summary.phaseMAE = mean(data.phaseError(:, :, :, trials), 4, "omitnan");
    bandCount = size(bandBins, 2);
    summary.bandGainMAE = NaN(bandCount, 2, 2);
    summary.bandPhaseMAE = NaN(bandCount, 2, 2);
    for bandIndex = 1:bandCount
        inBand = bandBins(:, bandIndex);
        % Each identifiable bin contributes equally to its primary band MAE.
        summary.bandGainMAE(bandIndex, :, :) = mean(summary.gainMAE(inBand, :, :), 1, "omitnan");
        summary.bandPhaseMAE(bandIndex, :, :) = mean(summary.phaseMAE(inBand, :, :), 1, "omitnan");
    end
    summary.welchGainMAE = mean(gain, 5, "omitnan");
    summary.welchPhaseMAE = mean(phase, 5, "omitnan");
    summary.welchGainMAE(:, :, :, 1) = summary.bandGainMAE;
    summary.welchPhaseMAE(:, :, :, 1) = summary.bandPhaseMAE;

    % The paired intervals use one band mean per realization. Their centers
    % can differ from bin-first MAE differences when valid bins vary by trial.
    [summary.gainDifference, summary.gainDifferenceHalfWidth, summary.gainPairedCount] = ...
        pairedDifference(gain);
    [summary.phaseDifference, summary.phaseDifferenceHalfWidth, summary.phasePairedCount] = ...
        pairedDifference(phase);

    summary.validBinPairs = sum(isfinite(data.gainError(:, :, 1, trials)), 4);
    summary.inputCoherence = median(data.inputCoherence(trials, :), 1, "omitnan");
    coherenceValues = data.inputCoherence(trials, :);
    coherenceValues(~isfinite(coherenceValues)) = NaN;
    summary.inputCoherenceIQR = prctile(coherenceValues, [25 75], 1);
    summary.inputPhaseDeg = NaN(1, bandCount);
    summary.inputPhaseIQR = NaN(2, bandCount);
    for band = 1:bandCount
        phaseRad = deg2rad(data.inputPhaseDeg(trials, band));
        [center, lower, upper] = tfa.circularSummary(phaseRad);
        summary.inputPhaseDeg(band) = rad2deg(center);
        summary.inputPhaseIQR(:, band) = rad2deg([lower; upper]);
    end
    summary.impulseMAE = mean(data.impulseError(:, :, trials), 3, "omitnan");
    summary.impulse = [];
    summary.psd = [];
    summary.outputCoherence = [];
    summary.frequencyGainMedian = [];
    summary.frequencyGainQ1 = [];
    summary.frequencyGainQ3 = [];
    summary.frequencyPhaseMedian = [];
    summary.frequencyPhaseQ1 = [];
    summary.frequencyPhaseQ3 = [];

    if isReference
        [summary.frequencyGainMedian, summary.frequencyGainQ1, summary.frequencyGainQ3] = ...
            responseSummary(data.gain(:, :, :, trials));
        [summary.frequencyPhaseMedian, summary.frequencyPhaseQ1, summary.frequencyPhaseQ3] = ...
            responseSummary(data.phaseDeg(:, :, :, trials));
        impulses = data.impulse(:, :, :, trials);
        [impulseMedian, impulseQ1, impulseQ3] = responseSummary(impulses);
        impulseMAE = mean(abs(impulses - targetImpulse), 4, "omitnan");
        summary.impulse = struct("lagSeconds", lagSeconds, "target", targetImpulse, ...
            "median", impulseMedian, "q1", impulseQ1, "q3", impulseQ3, "mae", impulseMAE);
        summary.psd = median(data.psd(:, :, trials), 3, "omitnan");
        coherence = data.outputCoherence(:, :, trials);
        coherence(~isfinite(coherence)) = NaN;
        summary.outputCoherence = struct("median", median(coherence, 3, "omitnan"), ...
            "q1", prctile(coherence, 25, 3), "q3", prctile(coherence, 75, 3));
    end
end

function [average, halfWidth, count] = pairedDifference(errors)
    % A positive SISO-minus-MISO difference means lower MISO error.
    difference = errors(:, :, 1, :, :) - errors(:, :, 2, :, :);
    average = mean(difference, 5, "omitnan");
    count = sum(isfinite(difference), 5);
    halfWidth = 1.96 * std(difference, 0, 5, "omitnan") ./ sqrt(count);
    halfWidth(count < 2) = NaN;
end

function [center, lower, upper] = responseSummary(response)
    dimensions = size(response, [1 2 3]);
    values = reshape(response, prod(dimensions), []).';
    center = reshape(median(values, 1, "omitnan"), dimensions);
    values(~isfinite(values)) = NaN;
    quartiles = prctile(values, [25 75], 1);
    lower = reshape(quartiles(1, :), dimensions);
    upper = reshape(quartiles(2, :), dimensions);
end
