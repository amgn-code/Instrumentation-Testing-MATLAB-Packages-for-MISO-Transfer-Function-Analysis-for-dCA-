function fig = plotInputCouplingFrequency(summary, edgesHz, names, frequencyLimitsHz)
    % plotInputCouplingFrequency Median and IQR of MAP-CO2 coherence at each frequency.
    [fig, layout] = newFigure("NC data", "MAP–CO_2 input coherence across frequency", 1, 1);
    subtitle(layout, "Median and IQR across participants at each frequency");
    ax = nexttile(layout);
    hold(ax, "on");
    selected = summary.frequencyHz >= frequencyLimitsHz(1) & summary.frequencyHz <= frequencyLimitsHz(2);
    frequency = summary.frequencyHz(selected);
    color = [0.00 0.35 0.65];
    shadeBounds(ax, frequency, summary.q1(selected), summary.q3(selected), color);
    plot(ax, frequency, summary.median(selected), Color=color, LineWidth=1.5, DisplayName="MAP–CO_2 median");
    formatAxes(ax, "Frequency (Hz)", "Magnitude-squared coherence");
    xlim(ax, frequencyLimitsHz);
    ylim(ax, [0 1]);
    bandTints(ax, edgesHz, names, [0 1]);
    legend(ax, Location="best");
end
