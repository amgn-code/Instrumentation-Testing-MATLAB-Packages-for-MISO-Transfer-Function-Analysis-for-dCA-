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
    drawTimeSeries(layout, elapsed, values, ["MAP", "CO_2", "CBV"], ...
        ["Change (mmHg)", "Change (mmHg)", "CBv change (%)"], "Elapsed time (s)");
end
