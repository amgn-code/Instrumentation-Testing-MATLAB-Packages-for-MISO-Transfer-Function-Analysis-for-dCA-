function fig = plotCoherenceAtCoupledLine(coherenceSummary, chanceLevel)
    % plotCoherenceAtCoupledLine Ordinary, partial and joint multiple output coherence.
    % chanceLevel is ordered ordinaryMap, ordinaryCo2, partialMap, partialCo2, multiple.
    arguments
        coherenceSummary table
        chanceLevel (1,5) double
    end

    [fig, layout] = newFigure("Coupled line", "Output coherences at the shared VVLF frequency", 2, 1);
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    series = ["CoherenceOrdinary", "CoherencePartial", "CoherenceMultiple"];
    seriesLabels = ["Ordinary", "Partial (other input controlled)", "Multiple (MAP + CO_2)"];
    seriesColors = [0.10 0.20 0.45; 0.30 0.55 0.80; 0.75 0.85 0.95];
    % Positions in chanceLevel, then the three chance levels shown for each pathway.
    ordinaryMap = 1; ordinaryCo2 = 2; partialMap = 3; partialCo2 = 4; multiple = 5;
    chanceIndex = [ordinaryMap, partialMap, multiple;      % MAP -> CBV
                   ordinaryCo2, partialCo2, multiple];     % CO2 -> CBV

    for row = 1:2
        rows = coherenceSummary.Pathway == pathways(row);
        levels = coherenceSummary.TargetCoherence(rows);

        ax = nexttile(layout, row);
        hold(ax, "on");
        for seriesIndex = 1:3
            name = series(seriesIndex);
            shadeBounds(ax, levels, coherenceSummary.(name + "_q1")(rows), ...
                coherenceSummary.(name + "_q3")(rows), seriesColors(seriesIndex, :));
            plot(ax, levels, coherenceSummary.(name + "_median")(rows), "o-", Color=seriesColors(seriesIndex, :), ...
                MarkerFaceColor=seriesColors(seriesIndex, :), LineWidth=1.5, DisplayName=seriesLabels(seriesIndex));
            yline(ax, chanceLevel(chanceIndex(row, seriesIndex)), "--", Color=seriesColors(seriesIndex, :), HandleVisibility="off");
        end
        title(ax, pathwayLabels(row) + ": coherence", Interpreter="tex");
        formatAxes(ax, "Target MAP–CO_2 input coherence", "Magnitude-squared output coherence");
        xlim(ax, [0 max(levels)]);
        ylim(ax, [0 1]);
        legend(ax, Location="best");

    end
end
