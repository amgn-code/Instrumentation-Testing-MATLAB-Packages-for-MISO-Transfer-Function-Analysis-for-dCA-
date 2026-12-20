function fig = plotParticipantResponses(perBin, edgesHz, names)
    % plotParticipantResponses Empirical cohort median and IQR for each pathway.
    arguments
        perBin (1,1) struct
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("NC transfer functions", "Participant median and IQR", 2, 2);
    pathways = ["mapCbv", "co2Cbv"];
    labels = ["MAP → CBV", "CO_2 → CBV"];
    models = ["siso", "miso"];
    colors = modelColors();
    frequency = perBin.siso.mapCbv.frequencyHz;

    for row = 1:2
        for column = 1:2
            ax = nexttile(layout, (row - 1) * 2 + column);
            hold(ax, "on");
            for modelIndex = 1:2
                model = models(modelIndex);
                response = perBin.(model).(pathways(row));
                if column == 1
                    center = response.gainMedian;
                    lower = response.gainQ1;
                    upperQuartile = response.gainQ3;
                else
                    center = rad2deg(response.phaseMedian);
                    lower = rad2deg(response.phaseQ1);
                    upperQuartile = rad2deg(response.phaseQ3);
                end
                color = colors(modelIndex, :);
                fill(ax, [frequency; flipud(frequency)], [lower; flipud(upperQuartile)], ...
                    color, FaceAlpha=0.15, EdgeColor="none", HandleVisibility="off");
                plot(ax, frequency, center, Color=color, LineWidth=1.6, DisplayName=upper(model));
            end
            if column == 1
                title(ax, labels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
            else
                title(ax, labels(row) + ": phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (deg, aligned)");
            end
            xlim(ax, [0 edgesHz(end)]);
            bandTints(ax, edgesHz, names, []);
            legend(ax, Location="best");
        end
    end
end
