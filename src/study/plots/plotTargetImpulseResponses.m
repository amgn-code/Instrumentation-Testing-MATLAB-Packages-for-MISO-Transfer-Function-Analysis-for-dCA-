function fig = plotTargetImpulseResponses(targetImpulse, timeLimitsSeconds, bandHz)
    % plotTargetImpulseResponses Band-limited impulse responses of the analytical target.
    arguments
        targetImpulse (1,1) struct
        timeLimitsSeconds (1,2) double
        bandHz (1,2) double
    end

    [fig, layout] = newFigure("Target transfer function", "Impulse responses", 1, 2);
    subtitle(layout, sprintf("Reconstruction band: %g–%g Hz", bandHz));
    pathways = ["mapCbv", "co2Cbv"];
    labels = ["MAP → CBV", "CO_2 → CBV"];
    colors = signalColors();

    for panel = 1:2
        ax = nexttile(layout, panel);
        impulse = targetImpulse.(pathways(panel));
        plot(ax, impulse.timeSeconds, impulse.response, Color=colors(panel, :), LineWidth=1.6);
        hold(ax, "on");
        yline(ax, 0, Color=[0.6 0.6 0.6], LineWidth=0.8);
        xline(ax, 0, Color=[0.8 0.8 0.8], LineWidth=0.8);
        title(ax, labels(panel), Interpreter="tex");
        formatAxes(ax, "Lag (s)", "Response (%/(mmHg·s))");
        xlim(ax, timeLimitsSeconds);
    end
end
