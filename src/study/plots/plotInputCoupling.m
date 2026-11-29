function fig = plotInputCoupling(inputCoupling, names, coherenceFloor)
    % plotInputCoupling NC MAP–CO2 band coherence and phase for every participant.
    arguments
        inputCoupling (1,1) struct
        names (:,1) string
        coherenceFloor (1,1) double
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
    yline(ax, coherenceFloor, "--", "Phase display cutoff", Color=[0.4 0.4 0.4], HandleVisibility="off");
    title(ax, "MAP–CO_2 coherence", Interpreter="tex");
    formatAxes(ax, "Band", "Band-average coherence");
    xticks(ax, 1:bandCount);
    xticklabels(ax, names);
    xlim(ax, [0.5 bandCount + 0.5]);
    ylim(ax, [0 1]);

    ax = nexttile(layout, 2);
    hold(ax, "on");
    for bandIndex = 1:bandCount
        shown = inputCoupling.coherence(:, bandIndex) > coherenceFloor;
        scatter(ax, bandIndex + spread(shown), inputCoupling.phaseDeg(shown, bandIndex), 16, color, "filled", ...
            MarkerFaceAlpha=0.4, HandleVisibility="off");
    end
    yline(ax, 0, Color=[0.6 0.6 0.6], HandleVisibility="off");
    title(ax, "MAP–CO_2 phase where coherence exceeds the display cutoff", Interpreter="tex");
    formatAxes(ax, "Band", "Phase (deg)");
    xticks(ax, 1:bandCount);
    xticklabels(ax, names);
    xlim(ax, [0.5 bandCount + 0.5]);
    ylim(ax, [-180 180]);
    yticks(ax, -180:90:180);
end
