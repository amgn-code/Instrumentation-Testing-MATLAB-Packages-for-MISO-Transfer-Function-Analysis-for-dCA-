function fig = plotTargetFit(target, perBin, edgesHz, names)
    % plotTargetFit Per-bin midpoints and cubic fit: gain, unwrapped and wrapped phase.
    arguments
        target (1,1) struct
        perBin (1,1) struct
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Target transfer function", "Stage 3: cubic fit", 2, 3);
    subtitle(layout, "Gray dots: per-bin SISO–MISO midpoints; black line: cubic fit");
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    binHz = perBin.siso.mapCbv.frequencyHz;
    denseHz = linspace(binHz(1), binHz(end), 500).';

    for row = 1:2
        pathway = pathways(row);
        fitPhase = target.(pathway).phaseFunction(denseHz);
        midpointPhase = target.(pathway).midpointPhase;

        for column = 1:3
            ax = nexttile(layout, (row - 1) * 3 + column);
            hold(ax, "on");

            if column == 1
                plot(ax, binHz, target.(pathway).midpointGain, ".", Color=[0.45 0.45 0.45], MarkerSize=12, ...
                    DisplayName="Per-bin midpoint");
                plot(ax, denseHz, target.(pathway).gainFunction(denseHz), "k-", LineWidth=1.8, DisplayName="Cubic fit");
                title(ax, pathwayLabels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
            elseif column == 2
                plot(ax, binHz, midpointPhase, ".", Color=[0.45 0.45 0.45], MarkerSize=12, DisplayName="Per-bin midpoint");
                plot(ax, denseHz, fitPhase, "k-", LineWidth=1.8, DisplayName="Cubic fit");
                title(ax, pathwayLabels(row) + ": unwrapped phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (rad)");
            else
                wrappedFit = angle(exp(1i * fitPhase));
                wrappedFit(find(abs(diff(wrappedFit)) > pi) + 1) = NaN;     % Break the line at each branch cut
                plot(ax, binHz, angle(exp(1i * midpointPhase)), ".", Color=[0.45 0.45 0.45], MarkerSize=12, ...
                    DisplayName="Per-bin midpoint");
                plot(ax, denseHz, wrappedFit, "k-", LineWidth=1.8, DisplayName="Cubic fit");
                title(ax, pathwayLabels(row) + ": wrapped phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (rad)");
                ylim(ax, [-pi pi]);
                yticks(ax, [-pi -pi/2 0 pi/2 pi]);
                yticklabels(ax, ["-\pi", "-\pi/2", "0", "\pi/2", "\pi"]);
            end
            xlim(ax, [0 edgesHz(end)]);
            bandTints(ax, edgesHz, names, []);
            legend(ax, Location="best");
        end
    end
end
