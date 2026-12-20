function fig = plotInputCoupling(inputCoupling, names, chanceCoherence)
    % plotInputCoupling All participant band estimates and median/IQR summaries.
    arguments
        inputCoupling (1,1) struct
        names (:,1) string
        chanceCoherence (:,1) double
    end

    [fig, layout] = newFigure("NC data", "MAP–CO_2 input coupling", 1, 2);
    bandCount = numel(names);
    subjectCount = size(inputCoupling.coherence, 1);
    spread = ((1:subjectCount).' - (subjectCount + 1) / 2) / subjectCount * 0.5;
    color = [0.00 0.35 0.65];

    ax = nexttile(layout, 1);
    hold(ax, "on");
    for bandIndex = 1:bandCount
        scatter(ax, bandIndex + spread, inputCoupling.coherence(:, bandIndex), 16, color, "filled", ...
            MarkerFaceAlpha=0.3, HandleVisibility="off");
        line(ax, [bandIndex bandIndex], [inputCoupling.coherenceQ1(bandIndex), inputCoupling.coherenceQ3(bandIndex)], ...
            Color="k", LineWidth=2, HandleVisibility="off");
    end
    plot(ax, 1:bandCount, inputCoupling.coherenceMedian, "o", MarkerFaceColor="k", MarkerEdgeColor="k", ...
        MarkerSize=9, LineStyle="none", DisplayName="Median");
    plot(ax, 1:bandCount, chanceCoherence, "x", Color=[0.4 0.4 0.4], ...
        MarkerSize=8, DisplayName="Independent inputs");
    title(ax, "MAP–CO_2 coherence", Interpreter="tex");
    formatAxes(ax, "Band", "Band-average coherence");
    xticks(ax, 1:bandCount);
    xticklabels(ax, names);
    xlim(ax, [0.5 bandCount + 0.5]);
    ylim(ax, [0 1]);
    legend(ax, Location="best");

    ax = nexttile(layout, 2);
    hold(ax, "on");
    for bandIndex = 1:bandCount
        center = inputCoupling.phaseMedianDeg(bandIndex);
        phase = inputCoupling.phaseDeg(:, bandIndex);
        % Display every participant on the equivalent branch nearest its band median.
        phase = center + rad2deg(angle(exp(1i * deg2rad(phase - center))));
        scatter(ax, bandIndex + spread, phase, 16, color, "filled", ...
            MarkerFaceAlpha=0.4, HandleVisibility="off");
        line(ax, [bandIndex bandIndex], [inputCoupling.phaseQ1Deg(bandIndex), inputCoupling.phaseQ3Deg(bandIndex)], ...
            Color="k", LineWidth=2, HandleVisibility="off");
    end
    plot(ax, 1:bandCount, inputCoupling.phaseMedianDeg, "o", MarkerFaceColor="k", MarkerEdgeColor="k", ...
        MarkerSize=9, LineStyle="none", DisplayName="Circular median");
    yline(ax, 0, Color=[0.6 0.6 0.6], HandleVisibility="off");
    title(ax, "MAP–CO_2 relative phase", Interpreter="tex");
    formatAxes(ax, "Band", "Phase (deg, median branch)");
    xticks(ax, 1:bandCount);
    xticklabels(ax, names);
    xlim(ax, [0.5 bandCount + 0.5]);
    legend(ax, Location="best");
end
