function fig = plotNcCoherences(ncCoherence, chanceLevel, coherenceNames, names)
    % plotNcCoherences Ordinary, partial and multiple coherence by band in the NC data.
    arguments
        ncCoherence (1,1) struct
        chanceLevel (1,:) double
        coherenceNames (1,:) string
        names (:,1) string
    end

    [fig, layout] = newFigure("NC data", "Coherences by band", 1, 3);
    subtitle(layout, "Dots: participants; large marker: median; bar: IQR; dashed: chance level with the same windows");
    colors = signalColors();
    panelTitles = ["Ordinary coherence", "Partial coherence", "Multiple coherence"];
    panelSeries = {["ordinaryMap", "ordinaryCo2"], ["partialMap", "partialCo2"], "multiple"};
    seriesColors = {colors(1:2, :), colors(1:2, :), colors(3, :)};
    seriesLabels = {["MAP → CBV", "CO_2 → CBV"], ["MAP → CBV | CO_2", "CO_2 → CBV | MAP"], "MAP + CO_2 → CBV"};
    bandCount = numel(names);

    for panel = 1:3
        ax = nexttile(layout, panel);
        hold(ax, "on");
        series = panelSeries{panel};

        for seriesIndex = 1:numel(series)
            name = series(seriesIndex);
            color = seriesColors{panel}(seriesIndex, :);
            shift = (seriesIndex - (numel(series) + 1) / 2) * 0.3;
            values = ncCoherence.(name).byBand;
            subjectCount = size(values, 1);
            spread = ((1:subjectCount).' - (subjectCount + 1) / 2) / subjectCount * 0.2;

            for bandIndex = 1:bandCount
                scatter(ax, bandIndex + shift + spread, values(:, bandIndex), 12, color, "filled", ...
                    MarkerFaceAlpha=0.3, HandleVisibility="off");
                line(ax, (bandIndex + shift) * [1 1], [ncCoherence.(name).q1(bandIndex), ncCoherence.(name).q3(bandIndex)], ...
                    Color="k", LineWidth=1.6, HandleVisibility="off");
            end
            plot(ax, (1:bandCount) + shift, ncCoherence.(name).median, "o", MarkerFaceColor=color, ...
                MarkerEdgeColor="k", MarkerSize=9, LineStyle="none", DisplayName=seriesLabels{panel}(seriesIndex));
            yline(ax, chanceLevel(coherenceNames == name), "--", Color=color, HandleVisibility="off");
        end

        title(ax, panelTitles(panel));
        formatAxes(ax, "Band", "Magnitude-squared coherence");
        xticks(ax, 1:bandCount);
        xticklabels(ax, names);
        xlim(ax, [0.5 bandCount + 0.5]);
        ylim(ax, [0 1]);
        legend(ax, Location="southeast");
    end
end
