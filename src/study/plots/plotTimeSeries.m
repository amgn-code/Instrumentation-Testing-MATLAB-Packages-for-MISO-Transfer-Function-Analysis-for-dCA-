function fig = plotTimeSeries(subjectData, subjectName)
    % plotTimeSeries Display the prepared analysis recording in native units.
    arguments
        subjectData (1,1) struct
        subjectName (1,1) string
    end

    [fig, layout] = newFigure(subjectName, "Time series", 3, 1);
    subtitle(layout, "Uniformly resampled, mean removed; CBv normalized to its mean", Color=[0.35 0.35 0.35]);
    recording = subjectData.timeseries;
    elapsed = recording.time - recording.time(1);
    values = [recording.map, recording.co2, recording.cbv];
    labels = ["MAP", "CO_2", "CBV"];
    units = ["Change (mmHg)", "Change (mmHg)", "CBv change (%)"];
    colors = signalColors();
    for panel = 1:numel(labels)
        ax = nexttile(layout, panel);
        plot(ax, elapsed, values(:, panel), Color=colors(panel, :), LineWidth=1.1);
        title(ax, labels(panel));
        formatAxes(ax, "Elapsed time (s)", units(panel));
        xlim(ax, [elapsed(1) elapsed(end)]);
    end
end
