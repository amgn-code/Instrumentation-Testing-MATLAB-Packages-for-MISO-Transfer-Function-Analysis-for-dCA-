function scores = scoreRealization(realization, conditions, fs, smoothingKernel, target, overlapFraction)
    % scoreRealization Apply each Welch condition to the start of one saved realization and score the lines.
    % One block of rows per condition, in the order of the conditions table.
    % realization is one element of the struct array made by generateRealizations.
    scores = table();

    for conditionIndex = 1:height(conditions)
        windowSamples = round(conditions.WindowSeconds(conditionIndex) * fs);
        overlapSamples = round(windowSamples * overlapFraction);
        recordSamples = round(conditions.RecordSeconds(conditionIndex) * fs);
        actualWindowCount = floor((recordSamples - windowSamples) / (windowSamples - overlapSamples)) + 1;
        assert(actualWindowCount == conditions.WindowCount(conditionIndex), ...
            "Recording duration does not give the requested number of Welch windows.");
        generated = realization.generated;
        assert(all([numel(generated.map), numel(generated.co2), numel(generated.cbv)] >= recordSamples), ...
            "A saved realization is shorter than the requested analysis recording.");

        % The recording is the first recordSamples samples. A noise condition rescales the saved CBV noise.
        recording.map = generated.map(1:recordSamples);
        recording.co2 = generated.co2(1:recordSamples);
        recording.cbv = generated.cbv(1:recordSamples);
        if ismember("NoiseScale", conditions.Properties.VariableNames)
            recording.cbv = generated.cbvNoNoise(1:recordSamples) ...
                + conditions.NoiseScale(conditionIndex) * generated.cbvNoise(1:recordSamples);
        end
        recording.plan = realization.linePlan;
        analysisSettings = struct("fs", fs, "window", hann(windowSamples), ...
            "overlapSamples", overlapSamples, "smoothingKernel", smoothingKernel, "epsilon", eps);
        [trial, frequencyInfo] = analyzeSignals(recording, analysisSettings, target);

        % Identify every row. (Column names keep the older words "FamilyID" and "Batch" so saved CSV files do not change.)
        rows = [trial.scores, frequencyInfo];
        rowCount = height(rows);
        rows.FamilyID = repmat(realization.id, rowCount, 1);
        rows.Trial = repmat(realization.trial, rowCount, 1);
        rows.Seed = repmat(realization.seed, rowCount, 1);
        rows.Batch = repmat(realization.batch, rowCount, 1);
        rows.Sweep = repmat(conditions.Sweep(conditionIndex), rowCount, 1);
        rows.WindowSeconds = repmat(conditions.WindowSeconds(conditionIndex), rowCount, 1);
        rows.WindowCount = repmat(conditions.WindowCount(conditionIndex), rowCount, 1);
        rows.RecordSamples = repmat(recordSamples, rowCount, 1);
        rows.TargetCoherence = repmat(realization.targetCoherence, rowCount, 1);
        rows.TargetPhaseDeg = repmat(realization.targetPhaseDeg, rowCount, 1);
        rows.RealizedCoherence = repmat(trial.realizedCoherence, rowCount, 1);
        rows.RealizedPhaseDeg = repmat(trial.realizedPhaseDeg, rowCount, 1);
        if ismember("CbvSnrDb", conditions.Properties.VariableNames)
            rows.CbvSnrDb = repmat(conditions.CbvSnrDb(conditionIndex), rowCount, 1);
        end
        scores = [scores; rows]; %#ok<AGROW>
    end
end
