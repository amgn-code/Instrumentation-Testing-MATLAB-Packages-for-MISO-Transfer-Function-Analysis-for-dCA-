function fig = plotRecoveryHeatmaps(summary, sweep, pathway, model, metric, conditions)
    % plotRecoveryHeatmaps VVLF error, bias and scatter without pooling input settings.
    arguments
        summary table
        sweep (1,1) string {mustBeMember(sweep, ["resolution", "averaging", "noise"])}
        pathway (1,1) string {mustBeMember(pathway, ["mapCbv", "co2Cbv"])}
        model (1,1) string {mustBeMember(model, ["SISO", "MISO"])}
        metric (1,1) string {mustBeMember(metric, ["gain", "phase"])}
        conditions table
    end

    summary = summary(summary.Band == "VVLF" & summary.Sweep == sweep, :);
    if metric == "gain"
        prefix = "GainError";
        unit = "relative gain error";
    else
        prefix = "PhaseErrorDeg";
        unit = "phase error (deg)";
    end
    columns = prefix + ["_medianAbsolute", "_bias", "_scatter"];
    statisticLabels = ["Median absolute error", "Bias magnitude", "Scatter (IQR)"];
    if metric == "phase"
        statisticLabels(3) = "Scatter (centered phase IQR)";
    end
    colorLimits = zeros(3, 2);
    for statisticIndex = 1:3
        values = abs(summary.(columns(statisticIndex)));
        finiteValues = values(isfinite(values));
        if isempty(finiteValues) || max(finiteValues) == 0
            colorLimits(statisticIndex, 2) = 1;
        else
            colorLimits(statisticIndex, 2) = max(finiteValues);
        end
    end

    summary = summary(summary.Sweep == sweep & summary.Pathway == pathway & summary.Method == model, :);
    if sweep == "resolution"
        levelName = "WindowSeconds";
        sweepLabel = "Window length (s)";
    elseif sweep == "averaging"
        levelName = "WindowCount";
        sweepLabel = "Number of 128 s windows";
    else
        levelName = "CbvSnrDb";
        sweepLabel = "CBv SNR (dB); lower SNR means more unexplained CBv variation";
    end
    levels = unique(summary.(levelName));
    if sweep == "noise", levels = flipud(levels); end
    stripLabels = string(levels.');
    if sweep ~= "noise"
        for levelIndex = 1:numel(levels)
            rows = conditions.(levelName) == levels(levelIndex);
            duration = conditions.RecordSeconds(rows);
            stripLabels(levelIndex) = stripLabels(levelIndex) + " (" + duration + " s record)";
        end
    end
    coherenceLevels = unique(summary.TargetCoherence);
    phaseLevels = unique(summary.TargetPhaseDeg);
    levelCount = numel(levels);
    coherenceCount = numel(coherenceLevels);
    phaseCount = numel(phaseLevels);
    maps = NaN(phaseCount, coherenceCount * levelCount, 3);

    for coherenceIndex = 1:coherenceCount
        for phaseIndex = 1:phaseCount
            for levelIndex = 1:levelCount
                rows = summary.TargetCoherence == coherenceLevels(coherenceIndex) ...
                    & summary.TargetPhaseDeg == phaseLevels(phaseIndex) ...
                    & summary.(levelName) == levels(levelIndex);
                assert(nnz(rows) == 1, "Each strip needs one complete condition summary.");
                column = (coherenceIndex - 1) * levelCount + levelIndex;
                for statisticIndex = 1:3
                    maps(phaseIndex, column, statisticIndex) = abs(summary.(columns(statisticIndex))(rows));
                end
            end
        end
    end

    pathwayLabel = replace(replace(pathway, "mapCbv", "MAP–CBv"), "co2Cbv", "CO₂–CBv");
    sweepTitle = replace(replace(replace(sweep, "resolution", "Window length"), ...
        "averaging", "Window count"), "noise", "Unexplained CBv variation");
    [fig, layout] = newFigure("VVLF · " + pathwayLabel + " · " + model, ...
        sweepTitle + " · " + metric + " recovery", 3, 1);
    fig.Position(3:4) = [1500 1200];
    layout.Padding = "loose";
    subtitle(layout, sweepLabel + " strips within every cell, left → right: " ...
        + strjoin(stripLabels, " | ") + newline ...
        + "Recordings per condition: " + strjoin(string(unique(summary.GroupCount).'), ", ") ...
        + "; 0* has no defined shared input phase");
    firstStrip = 0.5 + 0.5 / levelCount;
    lastStrip = coherenceCount + 0.5 - 0.5 / levelCount;
    coherenceLabels = string(coherenceLevels);
    coherenceLabels(coherenceLevels == 0) = "0*";

    for statisticIndex = 1:3
        ax = nexttile(layout, statisticIndex);
        imagesc(ax, [firstStrip lastStrip], [1 phaseCount], maps(:, :, statisticIndex), ...
            AlphaData=isfinite(maps(:, :, statisticIndex)));
        set(ax, YDir="normal");
        clim(ax, colorLimits(statisticIndex, :));
        xticks(ax, 1:coherenceCount);
        xticklabels(ax, coherenceLabels);
        yticks(ax, 1:phaseCount);
        yticklabels(ax, string(phaseLevels));
        xlim(ax, [0.5 coherenceCount + 0.5]);
        ylim(ax, [0.5 phaseCount + 0.5]);
        hold(ax, "on");
        xline(ax, (1:coherenceCount - 1) + 0.5, Color=[0.35 0.35 0.35], LineWidth=0.7);
        yline(ax, (1:phaseCount - 1) + 0.5, Color=[0.35 0.35 0.35], LineWidth=0.4);
        % Label the strips along the upper edge of the top-left cell.
        for levelIndex = 1:levelCount
            stripCenter = 0.5 + (levelIndex - 0.5) / levelCount;
            text(ax, stripCenter, phaseCount + 0.42, string(levels(levelIndex)), ...
                HorizontalAlignment="center", VerticalAlignment="top", ...
                FontName="Arial", FontSize=8, FontWeight="bold", ...
                Color="k", BackgroundColor="w", Margin=0.5, Clipping="on");
        end
        title(ax, statisticLabels(statisticIndex));
        formatAxes(ax, "Target MAP–CO_2 input coherence", "Target input phase (deg)");
        grid(ax, "off");
        colorScale = colorbar(ax);
        colorScale.Label.String = statisticLabels(statisticIndex) + " · " + unit;
    end
    colormap(fig, parula(256));
    drawnow;
end
