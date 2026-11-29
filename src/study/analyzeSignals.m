function [trial, frequencyInfo] = analyzeSignals(signals, analysisSettings, target)
    % analyzeSignals Estimate and score an existing recording without generating or changing it.
    % signals contains the retained MAP, CO2, CBV columns and their line plan.
    % analysisSettings supplies fs, window, overlapSamples, smoothingKernel and epsilon.
    % epsilon is the small floor that keeps divisions by zero power finite.
    % Optional frequencyInfo aligns generated/analysis frequencies with each score row.
    fs = analysisSettings.fs;
    plan = signals.plan;
    sharedIndex = find(plan.Type == "shared");

    % Estimate SISO and MISO and the coherences.
    spectra = tfa.welchSpectra([signals.map, signals.co2, signals.cbv], ...
        analysisSettings.window, analysisSettings.overlapSamples, fs, analysisSettings.smoothingKernel);

    % Keep the generated frequencies; score at the nearest positive analysis bin.
    % round chooses the higher-frequency bin on an exact half-bin tie.
    analysisPlan = plan;
    binSpacingHz = spectra.frequencyHz(2) - spectra.frequencyHz(1);
    analysisPlan.Bin = max(1, round(plan.FrequencyHz / binSpacingHz));
    assert(all(analysisPlan.Bin < numel(spectra.frequencyHz)), ...
        "study:analysisGrid", "A selected analysis bin lies outside the frequency grid.");

    epsilon = analysisSettings.epsilon;
    misoResponses = tfa.fitMiso(spectra, epsilon);

    estimates.siso.mapCbv = tfa.sisoResponse(spectra.mapCbv, spectra.mapPower, epsilon);
    estimates.siso.co2Cbv = tfa.sisoResponse(spectra.co2Cbv, spectra.co2Power, epsilon);
    estimates.miso.mapCbv = misoResponses(:, 1);
    estimates.miso.co2Cbv = misoResponses(:, 2);
    coherences = tfa.outputCoherences(spectra, epsilon, misoResponses);

    [scores, frequencyInfo] = lineErrors(analysisPlan, estimates, target, coherences, spectra.frequencyHz);

    sharedRow = analysisPlan.Bin(sharedIndex) + 1;
    realizedCoherence = abs(spectra.mapCo2(sharedRow))^2 ...
        / (spectra.mapPower(sharedRow) * spectra.co2Power(sharedRow));
    realizedPhaseDeg = rad2deg(angle(spectra.mapCo2(sharedRow)));

    trial.map = signals.map;
    trial.co2 = signals.co2;
    trial.cbv = signals.cbv;
    trial.plan = plan;
    trial.spectra = spectra;
    trial.estimates = estimates;
    trial.coherences = coherences;
    trial.scores = scores;
    trial.realizedCoherence = realizedCoherence;
    trial.realizedPhaseDeg = realizedPhaseDeg;
end
