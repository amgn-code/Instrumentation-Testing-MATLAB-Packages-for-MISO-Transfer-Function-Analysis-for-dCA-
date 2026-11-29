function fig = plotCoherencePhaseHeatmaps(heatmapSummary, metric)
    % plotCoherencePhaseHeatmaps Median absolute errors over target MAP–CO2 input coherence and phase.
    arguments
        heatmapSummary table
        metric (1,1) string {mustBeMember(metric, ["gain", "phase"])}
    end

    if metric == "gain"
        column = "GainError_medianAbsolute";
        unit = "Relative gain error";
    else
        column = "PhaseErrorDeg_medianAbsolute";
        unit = "Phase error (deg)";
    end

    [fig, layout] = newFigure("Coupled line", metric + " error, absolute", 2, 2);
    fig.Position(3:4) = [1300 780];
    layout.Padding = "loose";
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    methods = ["SISO", "MISO"];
    coherenceLevels = unique(heatmapSummary.TargetCoherence);
    phaseLevels = unique(heatmapSummary.TargetPhaseDeg);
    maps = NaN(numel(phaseLevels), numel(coherenceLevels), 2, 2);

    for methodIndex = 1:2
        for pathwayIndex = 1:2
            for coherenceIndex = 1:numel(coherenceLevels)
                for phaseIndex = 1:numel(phaseLevels)
                    rows = heatmapSummary.Method == methods(methodIndex) ...
                        & heatmapSummary.Pathway == pathways(pathwayIndex) ...
                        & heatmapSummary.TargetCoherence == coherenceLevels(coherenceIndex) ...
                        & heatmapSummary.TargetPhaseDeg == phaseLevels(phaseIndex);
                    if any(rows)
                        maps(phaseIndex, coherenceIndex, methodIndex, pathwayIndex) = heatmapSummary.(column)(rows);
                    end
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
