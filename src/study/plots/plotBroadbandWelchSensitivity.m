function figures = plotBroadbandWelchSensitivity(results, settings, referenceConditionId, bandNames)
    % Each column holds one window duration; the x-axis varies recording duration.
    reference = results(referenceConditionId);
    windowDurations = unique(settings.WindowSeconds);
    methods = ["SISO", "MISO"];
    paths = ["MAP to CBv", "EtCO₂ to CBv"];
    metricNames = ["Gain MAE (% CBv/mmHg)", "Phase MAE (degrees)"];
    figureNames = ["welchGainSensitivity", "welchPhaseSensitivity"];
    errors = {reference.welchGainMAE, reference.welchPhaseMAE};
    colors = lines(numel(bandNames));

    for metric = 1:2
        [fig, layout] = newFigure("Welch sensitivity", metricNames(metric), 2, numel(windowDurations));
        subtitle(layout, "Shared coupling reference; x-axis labels give recording duration and complete window count");
        values = errors{metric};
        for pathway = 1:2
            % Use one vertical scale across the three window lengths for a fair visual comparison.
            maximumError = max(values(:, pathway, :, :), [], "all", "omitnan");
            for windowIndex = 1:numel(windowDurations)
                windowSeconds = windowDurations(windowIndex);
                rows = find(settings.WindowSeconds == windowSeconds);
                [durations, order] = sort(settings.RecordSeconds(rows));
                rows = rows(order);
                ax = nexttile(layout, (pathway - 1) * numel(windowDurations) + windowIndex);
                hold(ax, "on");
                for band = 1:numel(bandNames)
                    for method = 1:2
                        style = "-o";
                        if method == 2
                            style = "--s";
                        end
                        bandError = reshape(values(band, pathway, method, rows), [], 1);
                        plot(ax, durations, bandError, style, Color=colors(band, :), ...
                            DisplayName=bandNames(band) + " " + methods(method));
                    end
                end
                title(ax, paths(pathway) + " — " + windowSeconds + " s windows");
                formatAxes(ax, "Recording duration (s) / windows", metricNames(metric));
                ylim(ax, [0 max(eps, 1.05 * maximumError)]);
                xticks(ax, durations);
                xticklabels(ax, compose("%g / %d", durations, settings.WindowCount(rows)));
            end
        end
        sharedLegend = legend(ax, Orientation="horizontal");
        sharedLegend.Layout.Tile = "south";
        figures.(figureNames(metric)) = fig;
    end
end
