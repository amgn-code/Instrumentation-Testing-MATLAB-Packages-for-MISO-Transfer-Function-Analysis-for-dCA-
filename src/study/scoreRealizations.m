function scores = scoreRealizations(simulationData, conditions, smoothingKernel, selectedIDs, options)
    % scoreRealizations Score every realization (or only the selected ones) under every condition.
    % Rows come out realization by realization and, inside each realization, condition by condition.
    % simulationData holds .simulation (settings that made the recordings), .target and .realization.
    % selectedIDs (optional) lists the realization ids to score; they are scored in saved order.
    % OverlapFraction is the fraction shared by consecutive Welch windows.
    arguments
        simulationData (1,1) struct
        conditions table
        smoothingKernel (1,:) double
        selectedIDs double = []
        options.OverlapFraction (1,1) double {mustBeGreaterThanOrEqual(options.OverlapFraction, 0), ...
            mustBeLessThan(options.OverlapFraction, 1)} = 0.5
    end

    fs = simulationData.simulation.fs;
    realization = simulationData.realization;
    if ~isempty(selectedIDs)
        realization = realization(ismember([realization.id], selectedIDs));
    end

    realizationCount = numel(realization);
    tables = cell(realizationCount, 1);
    for row = 1:realizationCount
        tables{row} = scoreRealization(realization(row), conditions, fs, smoothingKernel, ...
            simulationData.target, options.OverlapFraction);
        if mod(row, 100) == 0
            disp("Scored " + row + " of " + realizationCount + " realizations.");
        end
    end
    scores = vertcat(tables{:});
end
