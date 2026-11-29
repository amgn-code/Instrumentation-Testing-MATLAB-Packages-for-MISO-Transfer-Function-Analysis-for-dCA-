function plan = placeLines(simulation)
    % placeLines One line per band on a Welch bin centre. Band 1 (VVLF) is the coupled line.
    % Each other band gets a MAP-only or a CO2-only line, chosen by a fair coin.
    % Uses simulation.lines: bandNames, bandBins, binSpacingHz and minSpacingBins.
    %
    % Random draws, in order: one bin per band (repeated until the lines are far enough apart), then one coin flip per control band.
    maxPlacementAttempts = 1000;
    probabilityMapLine = 0.5;       % chance that a control-band line belongs to MAP rather than CO2

    lines = simulation.lines;
    bandCount = numel(lines.bandBins);
    accepted = false;
    attempts = 0;

    while ~accepted
        attempts = attempts + 1;
        assert(attempts <= maxPlacementAttempts, "study:placeLines", ...
            "No valid line placement for this window length.");

        bins = zeros(bandCount, 1);
        for bandIndex = 1:bandCount
            rows = lines.bandBins{bandIndex};
            bins(bandIndex) = rows(randi(numel(rows))) - 1;      % bin number k, with k = 0 at DC
        end
        accepted = all(diff(sort(bins)) >= lines.minSpacingBins);
    end

    types = strings(bandCount, 1);
    types(1) = "shared";
    for bandIndex = 2:bandCount
        if rand < probabilityMapLine
            types(bandIndex) = "MAP";
        else
            types(bandIndex) = "CO2";
        end
    end

    plan = table(lines.bandNames, (1:bandCount).', bins, bins * lines.binSpacingHz, types, ...
        VariableNames=["Band", "BandIndex", "Bin", "FrequencyHz", "Type"]);
end
