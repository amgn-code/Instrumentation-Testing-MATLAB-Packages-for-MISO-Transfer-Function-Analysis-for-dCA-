function fig = plotSimulatedPower(frequencyHz, generatedPower, frequencyLimitsHz)
    % plotSimulatedPower PSDs from one synthetic reference recording.
    arguments
        frequencyHz (:,1) double
        generatedPower (:,3) double
        frequencyLimitsHz (1,2) double
    end

    [fig, layout] = newFigure("Synthetic reference", "One example recording", 3, 1);
    selected = frequencyHz >= frequencyLimitsHz(1) ...
        & frequencyHz <= frequencyLimitsHz(2);
    colors = signalColors();
    labels = ["MAP", "CO_2", "CBv"];
    units = ["PSD (mmHg²/Hz)", "PSD (mmHg²/Hz)", "PSD (%²/Hz)"];

    for channel = 1:3
        ax = nexttile(layout);
        semilogy(ax, frequencyHz(selected), generatedPower(selected, channel), ...
            Color=colors(channel, :), LineWidth=1.4);
        title(ax, labels(channel), Interpreter="tex");
        formatAxes(ax, "Frequency (Hz)", units(channel));
        xlim(ax, frequencyLimitsHz);
    end
end
