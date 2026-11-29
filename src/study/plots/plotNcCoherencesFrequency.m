function fig = plotNcCoherencesFrequency(ncCoherence, edgesHz, names, frequencyLimitsHz)
    % plotNcCoherencesFrequency Ordinary, partial and multiple coherence median/IQR curves.
    [fig, layout] = newFigure("NC data", "Output coherences across frequency", 1, 3);
    subtitle(layout, "Median and IQR across participants at each frequency");
    colors = signalColors();
    panelTitles = ["Ordinary coherence", "Partial coherence", "Multiple coherence"];
    panelSeries = {["ordinaryMap", "ordinaryCo2"], ["partialMap", "partialCo2"], "multiple"};
    seriesColors = {colors(1:2, :), colors(1:2, :), colors(3, :)};
    seriesLabels = {["MAP → CBV", "CO_2 → CBV"], ["MAP → CBV | CO_2", "CO_2 → CBV | MAP"], "MAP + CO_2 → CBV"};

    for panel = 1:3
        ax = nexttile(layout, panel);
        hold(ax, "on");
        series = panelSeries{panel};

        for seriesIndex = 1:numel(series)
            summary = ncCoherence.(series(seriesIndex)).frequency;
            selected = summary.frequencyHz >= frequencyLimitsHz(1) & summary.frequencyHz <= frequencyLimitsHz(2);
            frequency = summary.frequencyHz(selected);
            color = seriesColors{panel}(seriesIndex, :);
            shadeBounds(ax, frequency, summary.q1(selected), summary.q3(selected), color);
            plot(ax, frequency, summary.median(selected), Color=color, LineWidth=1.5, ...
                DisplayName=seriesLabels{panel}(seriesIndex));
        end

        title(ax, panelTitles(panel));
        formatAxes(ax, "Frequency (Hz)", "Magnitude-squared coherence");
        xlim(ax, frequencyLimitsHz);
        ylim(ax, [0 1]);
        bandTints(ax, edgesHz, names, [0 1]);
        legend(ax, Location="southeast");
    end
end
