function fig = plotAnalyticalTargets(target, frequencyHz, edgesHz, names)
    % plotAnalyticalTargets Fixed analytical pathway responses at the analysis bins.
    arguments
        target (1,1) struct
        frequencyHz (:,1) double
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Peng model", "Analytical generating responses", 2, 2);
    pathways = ["mapCbv", "co2Cbv"];
    labels = ["MAP → CBV", "CO_2 → CBV"];
    colors = signalColors();

    for row = 1:2
        response = target.(pathways(row)).complexFunction(frequencyHz);
        for column = 1:2
            ax = nexttile(layout, (row - 1) * 2 + column);
            if column == 1
                plot(ax, frequencyHz, abs(response), Color=colors(row,:), LineWidth=1.6);
                title(ax, labels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
            else
                plot(ax, frequencyHz, rad2deg(unwrap(angle(response))), Color=colors(row,:), LineWidth=1.6);
                title(ax, labels(row) + ": phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (deg)");
            end
            xlim(ax, [0 edgesHz(end)]);
            bandTints(ax, edgesHz, names, []);
        end
    end
end
