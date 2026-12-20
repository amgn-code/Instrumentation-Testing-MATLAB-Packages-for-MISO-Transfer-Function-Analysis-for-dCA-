function [conditions, sweep, referenceId, uncoupledId] = buildCouplingConditions( ...
    names, measuredCoherenceGrid, phaseGridDeg, prescribedCoherenceGrid)
    % buildCouplingConditions Map four heatmap grids to unique physical conditions.
    % Grid columns correspond to bands, and the middle row holds each reference.
    arguments
        names (:,1) string
        measuredCoherenceGrid (:,:) double
        phaseGridDeg (:,:) double
        prescribedCoherenceGrid (:,:) double
    end

    bandCount = numel(names);
    coherenceCount = size(measuredCoherenceGrid, 1);
    phaseCount = size(phaseGridDeg, 1);
    referenceCoherence = prescribedCoherenceGrid(ceil(coherenceCount/2), :);
    referencePhase = phaseGridDeg(ceil(phaseCount/2), :);

    gridSize = coherenceCount * phaseCount * bandCount;
    bandName = strings(gridSize, 1);
    measuredCoherence = NaN(gridSize, 1);
    measuredPhaseDeg = NaN(gridSize, 1);
    allCoherence = repmat(referenceCoherence, gridSize + 2, 1);
    allPhaseDeg = repmat(referencePhase, gridSize + 2, 1);
    allCoherence(2, :) = 0;

    gridIndex = 0;
    for bandIndex = 1:bandCount
        for coherenceIndex = 1:coherenceCount
            for phaseIndex = 1:phaseCount
                gridIndex = gridIndex + 1;
                bandName(gridIndex) = names(bandIndex);
                measuredCoherence(gridIndex) = measuredCoherenceGrid(coherenceIndex, bandIndex);
                measuredPhaseDeg(gridIndex) = phaseGridDeg(phaseIndex, bandIndex);
                allCoherence(gridIndex + 2, bandIndex) = prescribedCoherenceGrid(coherenceIndex, bandIndex);
                allPhaseDeg(gridIndex + 2, bandIndex) = measuredPhaseDeg(gridIndex);
            end
        end
    end

    % Treat equivalent phase angles as the same setting. Phase is immaterial
    % wherever coherence is zero, including the uncoupled reference.
    canonicalPhaseDeg = mod(allPhaseDeg + 180, 360) - 180;
    canonicalPhaseDeg(allCoherence == 0) = 0;
    [~, uniqueRows, conditionIds] = unique([allCoherence, canonicalPhaseDeg], "rows", "stable");
    conditions = table((1:numel(uniqueRows)).', allCoherence(uniqueRows, :), canonicalPhaseDeg(uniqueRows, :), ...
        VariableNames=["ConditionId", "PrescribedCoherence", "PrescribedPhaseDeg"]);
    referenceId = conditionIds(1);
    uncoupledId = conditionIds(2);

    sweptCoherence = NaN(gridSize, 1);
    for bandIndex = 1:bandCount
        rows = bandName == names(bandIndex);
        mappedRows = conditionIds(2 + find(rows));
        sweptCoherence(rows) = conditions.PrescribedCoherence(mappedRows, bandIndex);
    end
    sweep = table(conditionIds(3:end), bandName, measuredCoherence, measuredPhaseDeg, sweptCoherence, ...
        VariableNames=["ConditionId", "SweepBand", "MeasuredCoherenceTarget", ...
        "MeasuredPhaseDeg", "PrescribedCoherenceLevel"]);
end
