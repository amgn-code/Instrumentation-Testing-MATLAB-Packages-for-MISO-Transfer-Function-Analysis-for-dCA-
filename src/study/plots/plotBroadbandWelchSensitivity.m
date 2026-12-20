function figureHandle = plotBroadbandWelchSensitivity(results, settings, referenceConditionId, bandNames)
    % Show changes in finite-record MAE with recording length and window duration.
    reference = results(referenceConditionId);
    figureHandle = figure("Color", "w", "Name", "Welch sensitivity", "Position", [100 100 1260 800]);
    layout = tiledlayout(2, 2, TileSpacing="compact");
    methods = ["SISO", "MISO"];
    paths = ["MAP to CBv", "EtCO₂ to CBv"];
    metricNames = ["Gain MAE (% CBv/mmHg)", "Phase MAE (degrees)"];
    errors = {reference.welchGainMAE, reference.welchPhaseMAE};
    conditionLabels = compose("%g s / %d", settings.WindowSeconds, settings.WindowCount);
    conditionLabels(1) = "128 s / 3 (primary)";
    colors = lines(numel(bandNames));
    for pathway = 1:2
        for metric = 1:2
            axisHandle = nexttile(layout);
            hold(axisHandle, "on");
            values = errors{metric};
            for band = 1:numel(bandNames)
                for method = 1:2
                    style = "-o";
                    if method == 2
                        style = "--s";
                    end
                    plot(axisHandle, 1:height(settings), reshape(values(band, pathway, method, :), [], 1), ...
                        style, Color=colors(band, :), DisplayName=bandNames(band) + " " + methods(method));
                end
            end
            title(axisHandle, paths(pathway));
            ylabel(axisHandle, metricNames(metric));
            xticks(axisHandle, 1:height(settings));
            xticklabels(axisHandle, conditionLabels);
            xtickangle(axisHandle, 25);
            xlabel(axisHandle, "Welch window duration / window count");
            grid(axisHandle, "on");
            if pathway == 1 && metric == 2
                legend(axisHandle, Location="bestoutside");
            end
        end
    end
    title(layout, "Welch sensitivity at the shared coupling reference");
end
