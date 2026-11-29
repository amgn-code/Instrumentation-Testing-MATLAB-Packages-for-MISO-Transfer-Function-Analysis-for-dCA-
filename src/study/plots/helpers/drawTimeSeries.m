function drawTimeSeries(layout, time, values, labels, units, timeLabel)
    colors = [0.00 0.35 0.65; 0.80 0.30 0.10; 0.45 0.25 0.65];

    for panel = 1:numel(labels)
        ax = nexttile(layout, panel);
        plot(ax, time, values(:, panel), Color=colors(mod(panel - 1, 3) + 1, :), LineWidth=1.1);
        title(ax, labels(panel));
        formatAxes(ax, timeLabel, units(panel));
        xlim(ax, [time(1) time(end)]);
    end
end
