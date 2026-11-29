function fig = plotBandLayout(group, edgesHz, names, frequencyLimitsHz)
    % plotBandLayout Median MAP and CO2 power with the four band tints and one tick per bin.
    arguments
        group (1,1) struct
        edgesHz (:,1) double
        names (:,1) string
        frequencyLimitsHz (1,2) double
    end

    [fig, layout] = newFigure("Dataset reference", "Frequency bands", 1, 1);
    fig.Position(4) = 520;
    ax = nexttile(layout);
    colors = signalColors();
    selected = group.frequencyHz >= frequencyLimitsHz(1) & group.frequencyHz <= frequencyLimitsHz(2);
    frequency = group.frequencyHz(selected);
    mapMedian = group.spectra.mapPower.median(selected);
    co2Median = group.spectra.co2Power.median(selected);

    positive = [mapMedian(mapMedian > 0); co2Median(co2Median > 0)];
    yLimits = [min(positive) / 3, max(positive) * 3];
    set(ax, YScale="log");
    ylim(ax, yLimits);
    xlim(ax, frequencyLimitsHz);
    hold(ax, "on");

    binSpacingHz = group.frequencyHz(2) - group.frequencyHz(1);
    binHz = (1:floor(frequencyLimitsHz(2) / binSpacingHz)).' * binSpacingHz;
    tickX = [binHz.'; binHz.'; NaN(1, numel(binHz))];
    tickY = repmat([yLimits(1); yLimits(1) * 1.5; NaN], 1, numel(binHz));
    plot(ax, tickX(:), tickY(:), Color=[0.25 0.25 0.25], LineWidth=0.5, HandleVisibility="off");

    plot(ax, frequency, mapMedian, Color=colors(1, :), LineWidth=1.6, DisplayName="MAP");
    plot(ax, frequency, co2Median, Color=colors(2, :), LineWidth=1.6, DisplayName="CO_2");
    bandTints(ax, edgesHz, names, yLimits);
    legend(ax, Location="northeast");
    formatAxes(ax, "Frequency (Hz)", "PSD (mmHg^2/Hz)");
end
