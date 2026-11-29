function realization = generateRealizations(simulation, target, realizationIndex)
    % generateRealizations One synthetic recording for every row of realizationIndex.
    % Each realization starts from rng(Seed), so it can be regenerated exactly.
    % The caller's random stream is restored afterwards, even if generation fails.
    %
    % realizationIndex needs the columns FamilyID, Trial, Seed, Batch, TargetCoherence and
    % TargetPhaseDeg. (The column names keep the older word "Family" so saved CSV files do not change.)
    %
    % The result is a struct array. For realization(k):
    %   id, trial, seed, batch, targetCoherence, targetPhaseDeg   what was asked for
    %   linePlan                                                  where the lines were placed
    %   generated.map, .co2, .cbv                                 the signals an estimator sees
    %   generated.cbvNoNoise, .cbvNoise                           the two parts of CBv, so the noise can be rescaled
    rngBefore = rng;
    restoreRng = onCleanup(@() rng(rngBefore));

    realizationCount = height(realizationIndex);
    for row = 1:realizationCount
        rng(realizationIndex.Seed(row), "twister");
        signals = generateSignals(simulation, target, ...
            realizationIndex.TargetCoherence(row), realizationIndex.TargetPhaseDeg(row));

        realization(row).id = realizationIndex.FamilyID(row);
        realization(row).trial = realizationIndex.Trial(row);
        realization(row).seed = realizationIndex.Seed(row);
        realization(row).batch = realizationIndex.Batch(row);
        realization(row).targetCoherence = realizationIndex.TargetCoherence(row);
        realization(row).targetPhaseDeg = realizationIndex.TargetPhaseDeg(row);
        realization(row).linePlan = signals.plan;
        realization(row).generated = struct("map", signals.map, "co2", signals.co2, "cbv", signals.cbv, ...
            "cbvNoNoise", signals.cbvNoNoise, "cbvNoise", signals.cbvNoise);

        if mod(row, 100) == 0
            disp("Generated " + row + " of " + realizationCount + " realizations.");
        end
    end
end
