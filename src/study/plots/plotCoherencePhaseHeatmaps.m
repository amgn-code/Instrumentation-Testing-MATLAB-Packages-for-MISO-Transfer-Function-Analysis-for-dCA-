function fig = plotCoherencePhaseHeatmaps(sweepResults, metric)
    % plotCoherencePhaseHeatmaps Median absolute errors over target MAP–CO2 input coherence and phase.
    arguments
        sweepResults table
        metric (1,1) string {mustBeMember(metric, ["gain", "phase"])}
    end

    if metric == "gain"
        column = "GainError";
        unit = "Relative gain error";
    else
        column = "PhaseErrorDeg";
        unit = "Phase error (deg)";
    end

    [fig, layout] = newFigure("Coupled line", metric + " error, absolute", 2, 2);
    fig.Position(3:4) = [1300 780];
    layout.Padding = "loose";
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    methods = ["SISO", "MISO"];
    coherenceLevels = unique(sweepResults.TargetCoherence);
    phaseLevels = unique(sweepResults.TargetPhaseDeg);
    maps = NaN(numel(phaseLevels), numel(coherenceLevels), 2, 2);

    for methodIndex = 1:2
        for pathwayIndex = 1:2
            for coherenceIndex = 1:numel(coherenceLevels)
                for phaseIndex = 1:numel(phaseLevels)
                    rows = sweepResults.Method == methods(methodIndex) ...
                        & sweepResults.Pathway == pathways(pathwayIndex) ...
                        & sweepResults.TargetCoherence == coherenceLevels(coherenceIndex) ...
                        & sweepResults.TargetPhaseDeg == phaseLevels(phaseIndex);
                    values = abs(sweepResults.(column)(rows));
                    maps(phaseIndex, coherenceIndex, methodIndex, pathwayIndex) = median(values, "omitnan");
                end
            end
        end
    end

    finiteValues = maps(isfinite(maps));
    colorLimits = [0, max(finiteValues)];

    for methodIndex = 1:2
        for pathwayIndex = 1:2
            ax = nexttile(layout, (methodIndex - 1) * 2 + pathwayIndex);
            imagesc(ax, coherenceLevels, phaseLevels, maps(:, :, methodIndex, pathwayIndex));
            set(ax, YDir="normal");
            clim(ax, colorLimits);
            title(ax, methods(methodIndex) + " · " + pathwayLabels(pathwayIndex), Interpreter="tex");
            formatAxes(ax, "Target MAP–CO_2 input coherence", "Target MAP–CO_2 input phase (deg)");
            grid(ax, "off");
        end
    end

    colormap(fig, parula(256));
    colorScale = colorbar(ax);
    colorScale.Layout.Tile = "east";
    colorScale.Label.String = unit;
end
