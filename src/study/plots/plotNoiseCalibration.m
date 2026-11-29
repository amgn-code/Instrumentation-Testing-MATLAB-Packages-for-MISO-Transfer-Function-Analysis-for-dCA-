function fig = plotNoiseCalibration(summary, ncRange, chanceLevel, names)
    % plotNoiseCalibration Multiple coherence as independent CBv variation increases.
    arguments
        summary table
        ncRange (1,2) double
        chanceLevel (1,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Simulation", "Multiple coherence as unexplained CBv variation increases", 1, 1);
    fig.Position(4) = 520;
    ax = nexttile(layout);
    hold(ax, "on");
    levels = sort(unique(summary.CbvSnrDb), "descend");
    lineColors = [0.15 0.35 0.65; 0.25 0.55 0.30; 0.80 0.55 0.10; 0.80 0.30 0.45];

    fill(ax, [max(levels) min(levels) min(levels) max(levels)], ncRange([1 1 2 2]), [0.5 0.5 0.5], ...
        FaceAlpha=0.2, EdgeColor="none", DisplayName="NC interquartile range");
    yline(ax, chanceLevel, "--", Color=[0.3 0.3 0.3], DisplayName="Chance level");

    for bandIndex = 1:numel(names)
        rows = summary.Band == names(bandIndex);
        [xValues, order] = sort(summary.CbvSnrDb(rows), "descend");
        medians = summary.CoherenceMultiple_median(rows);
        lower = summary.CoherenceMultiple_q1(rows);
        upper = summary.CoherenceMultiple_q3(rows);
        shadeBounds(ax, xValues, lower(order), upper(order), lineColors(bandIndex, :));
        plot(ax, xValues, medians(order), "o-", Color=lineColors(bandIndex, :), MarkerFaceColor=lineColors(bandIndex, :), ...
            LineWidth=1.5, DisplayName=names(bandIndex));
    end

    set(ax, XDir="reverse");
    xticks(ax, sort(levels));
    ylim(ax, [0 1]);
    legend(ax, Location="southwest");
    formatAxes(ax, "Nominal full-family CBv SNR (dB); unexplained variation increases →", "Median multiple coherence at the line bins");
end
