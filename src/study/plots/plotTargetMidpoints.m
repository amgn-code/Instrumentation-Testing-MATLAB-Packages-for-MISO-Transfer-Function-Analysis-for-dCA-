function fig = plotTargetMidpoints(perBin, edgesHz, names)
    % plotTargetMidpoints SISO/MISO median points and their per-bin midpoint line.
    arguments
        perBin (1,1) struct
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Target transfer function", "Stage 2: per-bin midpoints", 2, 2);
    subtitle(layout, "Points: SISO and MISO medians; black line: their midpoint before fitting");
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    quantities = ["gain", "phase"];
    models = ["siso", "miso"];
    colors = 0.5 * modelColors() + 0.5;

    for row = 1:2
        pathway = pathways(row);
        frequency = perBin.siso.(pathway).frequencyHz;

        for column = 1:2
            ax = nexttile(layout, (row - 1) * 2 + column);
            hold(ax, "on");
            quantity = quantities(column);

            for modelIndex = 1:2
                model = models(modelIndex);
                values = perBin.(model).(pathway).(quantity + "Median");
                plot(ax, frequency, values, ".", Color=colors(modelIndex, :), ...
                    MarkerSize=12, DisplayName=upper(model) + " median");
            end

            midpoint = perBin.midpoint.(pathway).(quantity);
            plot(ax, frequency, midpoint, "k-", LineWidth=1.8, DisplayName="Midpoint");

            if column == 1
                title(ax, pathwayLabels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
            else
                title(ax, pathwayLabels(row) + ": unwrapped phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (rad)");
            end
            xlim(ax, [0 edgesHz(end)]);
            bandTints(ax, edgesHz, names, []);
            legend(ax, Location="best");
        end
    end
end
