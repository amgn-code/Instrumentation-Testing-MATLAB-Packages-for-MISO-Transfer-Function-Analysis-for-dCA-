function fig = plotTargetPerBin(perBin, edgesHz, names)
    % plotTargetPerBin Per-bin SISO and MISO medians with every participant behind them.
    arguments
        perBin (1,1) struct
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Target transfer function", "Stage 1: per-bin medians", 2, 2);
    subtitle(layout, "Each dot is one participant; lines are the medians across participants");
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    quantities = ["gain", "alignedPhase"];
    models = ["siso", "miso"];
    colors = modelColors();
    frequency = perBin.siso.mapCbv.frequencyHz;

    for row = 1:2
        for column = 1:2
            ax = nexttile(layout, (row - 1) * 2 + column);
            hold(ax, "on");
            allValues = [];

            for modelIndex = 1:2
                model = models(modelIndex);
                values = perBin.(model).(pathways(row)).(quantities(column));
                subjectCount = size(values, 1);
                xValues = repmat(frequency.', subjectCount, 1);
                scatter(ax, xValues(:), values(:), 8, colors(modelIndex, :), ...
                    "filled", MarkerFaceAlpha=0.18, HandleVisibility="off");
                allValues = [allValues; values(:)]; %#ok<AGROW>
            end

            for modelIndex = 1:2
                model = models(modelIndex);
                if column == 1
                    center = perBin.(model).(pathways(row)).gainMedian;
                else
                    center = perBin.(model).(pathways(row)).phaseMedian;
                end
                plot(ax, frequency, center, "-", Color=0.6 * colors(modelIndex, :), LineWidth=1.8, ...
                    DisplayName=upper(model) + " median");
            end

            if column == 1
                title(ax, pathwayLabels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
                ylim(ax, [0, tfa.percentile(allValues(isfinite(allValues)), 97)]);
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
