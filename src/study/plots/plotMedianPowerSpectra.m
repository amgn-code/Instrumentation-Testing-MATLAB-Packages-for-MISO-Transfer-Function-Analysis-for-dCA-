function fig = plotMedianPowerSpectra(group, label, frequencyLimitsHz, options)
    % plotMedianPowerSpectra Display median power and IQR across recordings on a log axis.
    arguments
        group (1,1) struct
        label (1,1) string
        frequencyLimitsHz (1,2) double
        options.Units (1,3) string = ["PSD (mmHg^2/Hz)", "PSD (mmHg^2/Hz)", "PSD (%^2/Hz)"]
    end

    [fig, layout] = newFigure(label, "Median power spectra", 3, 1);
    subtitle(layout, "Median and IQR across subjects");
    selected = group.frequencyHz >= frequencyLimitsHz(1) & group.frequencyHz <= frequencyLimitsHz(2);
    fields = ["mapPower", "co2Power", "cbvPower"];
    labels = ["MAP", "CO_2", "CBV"];
    colors = signalColors();

    for panel = 1:3
        ax = nexttile(layout, panel);
        curve = group.spectra.(fields(panel));
        hold(ax, "on");
        shadeBounds(ax, group.frequencyHz(selected), curve.q1(selected), curve.q3(selected), colors(panel, :));
        plot(ax, group.frequencyHz(selected), curve.median(selected), Color=colors(panel, :), LineWidth=1.5);
        set(ax, YScale="log");
        title(ax, labels(panel), Interpreter="tex");
        formatAxes(ax, "Frequency (Hz)", options.Units(panel));
        xlim(ax, frequencyLimitsHz);
    end
end
