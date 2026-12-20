function fig = plotParticipantImpulseResponses(participantImpulse, timeLimitsSeconds, bandHz)
    % plotParticipantImpulseResponses Empirical SISO and MISO impulse median and IQR.
    arguments
        participantImpulse (1,1) struct
        timeLimitsSeconds (1,2) double
        bandHz (1,2) double
    end

    [fig, layout] = newFigure("NC transfer functions", "Participant impulse responses", 1, 2);
    subtitle(layout, sprintf("Reconstruction band: %g–%g Hz", bandHz));
    pathways = ["mapCbv", "co2Cbv"];
    labels = ["MAP → CBV", "CO_2 → CBV"];
    models = ["siso", "miso"];
    colors = modelColors();

    for panel = 1:2
        ax = nexttile(layout, panel);
        hold(ax, "on");
        for modelIndex = 1:2
            model = models(modelIndex);
            impulse = participantImpulse.(model).(pathways(panel));
            lag = impulse.timeSeconds;
            color = colors(modelIndex, :);
            fill(ax, [lag; flipud(lag)], [impulse.q1; flipud(impulse.q3)], ...
                color, FaceAlpha=0.15, EdgeColor="none", HandleVisibility="off");
            plot(ax, lag, impulse.median, Color=color, LineWidth=1.6, DisplayName=upper(model));
        end
        yline(ax, 0, Color=[0.6 0.6 0.6], HandleVisibility="off");
        xline(ax, 0, Color=[0.8 0.8 0.8], HandleVisibility="off");
        title(ax, labels(panel), Interpreter="tex");
        formatAxes(ax, "Lag (s)", "Response (%/(mmHg·s))");
        xlim(ax, timeLimitsSeconds);
        legend(ax, Location="best");
    end
end
