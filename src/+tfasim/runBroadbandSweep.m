function results = runBroadbandSweep(simulation, target, couplingConditions, settings, ...
        referenceConditionId, trialsPerCondition, masterSeed, overlapFraction, smoothingKernel, resultsFolder)
    % Generate each recording once, then score all its Welch settings before saving.
    fs = simulation.fs;
    bandEdgesHz = simulation.frequencyBandEdgesHz(:);
    analyses = prepareRecoveryAnalysis(settings, target, fs, overlapFraction, bandEdgesHz);
    primary = analyses(1);
    frequencyHz = primary.frequencyHz(primary.keep);
    primaryBandBins = primary.bandBins(primary.keep, :);
    binCount = numel(frequencyHz);
    bandCount = numel(bandEdgesHz) - 1;
    settingCount = height(settings);
    conditionCount = height(couplingConditions);
    windowSamples = numel(primary.window);
    impulseBand = bandEdgesHz([1 end]).';
    targetImpulse = NaN(windowSamples, 2);
    for pathway = 1:2
        reconstruction = tfa.impulseResponse(primary.target(:, pathway), fs, windowSamples, impulseBand);
        targetImpulse(:, pathway) = reconstruction.response;
    end
    % Use the full shared reconstruction lag grid for the scalar impulse MAE.
    lagSeconds = reconstruction.timeSeconds;

    % Save the numerical responses so a change to their equations invalidates old checkpoints.
    synthesisSamples = round(fs * simulation.durationSeconds);
    synthesisFrequencyHz = (0:floor(synthesisSamples / 2)).' * fs / synthesisSamples;
    synthesisTarget = [target.mapCbv.complexFunction(synthesisFrequencyHz), ...
        target.co2Cbv.complexFunction(synthesisFrequencyHz)];

    % These settings identify a run. The realization count may be increased on resume.
    runSettings = struct("simulation", simulation, "parameters", target.parameters, ...
        "synthesisFrequencyHz", synthesisFrequencyHz, "synthesisTarget", synthesisTarget, ...
        "couplingConditions", couplingConditions, "analysisSettings", settings, ...
        "referenceConditionId", referenceConditionId, "masterSeed", masterSeed, ...
        "overlapFraction", overlapFraction, "smoothingKernel", smoothingKernel);
    settingsFile = fullfile(resultsFolder, "sweep-settings.mat");
    if isfile(settingsFile)
        saved = load(settingsFile, "runSettings");
        if ~isequaln(saved.runSettings, runSettings)
            error("Sweep settings changed. Choose a new output folder for this run.");
        end
    else
        save(settingsFile, "runSettings");
    end

    results = repmat(struct(), conditionCount, 1);
    for conditionIndex = 1:conditionCount
        conditionId = couplingConditions.ConditionId(conditionIndex);
        coherence = couplingConditions.PrescribedCoherence(conditionIndex, :);
        phaseDeg = couplingConditions.PrescribedPhaseDeg(conditionIndex, :);
        isReference = conditionId == referenceConditionId;
        checkpointFile = fullfile(resultsFolder, sprintf("condition-%03d.mat", conditionId));
        data = struct();
        if isfile(checkpointFile)
            saved = load(checkpointFile, "data");
            data = saved.data;
        end

        completedCount = 0;
        if isfield(data, "seed")
            completedCount = numel(data.seed);
        end
        if completedCount < trialsPerCondition
            data = extendArrays(data, trialsPerCondition, binCount, bandCount, ...
                settingCount, windowSamples, isReference);
            for trial = completedCount + 1:trialsPerCondition
                % The same condition and trial get the same seed when the count grows.
                seed = mod(masterSeed + (trial - 1) * conditionCount + conditionIndex - 1, 2^32);
                recording = tfasim.generateBroadbandRecording(simulation, target, coherence, phaseDeg, seed);
                for settingIndex = 1:settingCount
                    isPrimary = settingIndex == 1;
                    score = tfasim.scoreBroadbandRecording(recording, analyses(settingIndex), ...
                        fs, smoothingKernel, bandEdgesHz, isPrimary);
                    data.bandGainError(:, :, :, settingIndex, trial) = score.bandGainError;
                    data.bandPhaseError(:, :, :, settingIndex, trial) = score.bandPhaseError;
                    if isPrimary
                        data.gainError(:, :, :, trial) = score.gainError;
                        data.phaseError(:, :, :, trial) = score.phaseError;
                        data.inputCoherence(trial, :) = score.inputCoherence;
                        data.inputPhaseDeg(trial, :) = score.inputPhaseDeg;
                        impulseError = abs(score.impulse - targetImpulse);
                        data.impulseError(:, :, trial) = reshape(mean(impulseError, 1), 2, 2);
                        if isReference
                            data.gain(:, :, :, trial) = score.gain;
                            data.phaseDeg(:, :, :, trial) = score.phaseDeg;
                            data.impulse(:, :, :, trial) = score.impulse;
                            data.psd(:, :, trial) = score.psd;
                            data.outputCoherence(:, :, trial) = score.outputCoherence;
                        end
                    end
                end
                data.seed(trial) = seed;
            end

            % Each completed condition is saved atomically and can be extended.
            temporaryFile = checkpointFile + ".tmp";
            save(temporaryFile, "data", "-v7", "-mat");
            movefile(temporaryFile, checkpointFile, "f");
        end

        summary = tfasim.summarizeBroadbandCondition(data, trialsPerCondition, frequencyHz, ...
            primaryBandBins, targetImpulse, lagSeconds, isReference);
        if conditionIndex == 1
            results = repmat(summary, conditionCount, 1);
        end
        results(conditionId) = summary;
        fprintf("Condition %d of %d, %d realizations scored.\n", ...
            conditionIndex, conditionCount, trialsPerCondition);
    end
end

function data = extendArrays(data, trialCount, binCount, bandCount, settingCount, windowSamples, isReference)
    % One column or trailing array dimension holds each reproducible realization.
    data.seed(trialCount) = NaN;
    data.gainError(binCount, 2, 2, trialCount) = NaN;
    data.phaseError(binCount, 2, 2, trialCount) = NaN;
    data.bandGainError(bandCount, 2, 2, settingCount, trialCount) = NaN;
    data.bandPhaseError(bandCount, 2, 2, settingCount, trialCount) = NaN;
    data.inputCoherence(trialCount, bandCount) = NaN;
    data.inputPhaseDeg(trialCount, bandCount) = NaN;
    data.impulseError(2, 2, trialCount) = NaN;
    if isReference
        data.gain(binCount, 2, 2, trialCount) = NaN;
        data.phaseDeg(binCount, 2, 2, trialCount) = NaN;
        data.impulse(windowSamples, 2, 2, trialCount) = NaN;
        data.psd(binCount, 3, trialCount) = NaN;
        data.outputCoherence(binCount, 5, trialCount) = NaN;
    end
end

function analyses = prepareRecoveryAnalysis(settings, target, fs, overlapFraction, bandEdgesHz)
    % Prepare each Welch grid and evaluate the known responses at its exact bins.
    analyses = repmat(struct(), height(settings), 1);
    for settingIndex = 1:height(settings)
        windowSamples = round(fs * settings.WindowSeconds(settingIndex));
        frequencyHz = (0:floor(windowSamples / 2)).' * fs / windowSamples;
        analyses(settingIndex).window = hann(windowSamples);
        analyses(settingIndex).overlapSamples = round(overlapFraction * windowSamples);
        analyses(settingIndex).recordSamples = round(fs * settings.RecordSeconds(settingIndex));
        if analyses(settingIndex).recordSamples < windowSamples
            error("A requested Welch window is longer than its recording.");
        end

        bandBins = frequencyHz >= bandEdgesHz(1:end-1).' ...
            & frequencyHz < bandEdgesHz(2:end).';
        analyses(settingIndex).bandBins = bandBins;
        analyses(settingIndex).keep = any(bandBins, 2);
        analyses(settingIndex).frequencyHz = frequencyHz;
        analyses(settingIndex).target = [target.mapCbv.complexFunction(frequencyHz), ...
            target.co2Cbv.complexFunction(frequencyHz)];
    end
end
