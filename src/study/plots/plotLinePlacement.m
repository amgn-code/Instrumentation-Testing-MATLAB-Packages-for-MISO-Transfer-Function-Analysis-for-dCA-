function fig = plotLinePlacement(plan, referencePower, frequencyHz, edgesHz, names)
    % plotLinePlacement Selected frequencies and NC PSD samples used for amplitude scaling.
    arguments
        plan table
        referencePower (:,3) double
        frequencyHz (:,1) double
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("Simulation", "Line frequencies and NC PSD samples", 1, 1);
    fig.Position(4) = 520;
    ax = nexttile(layout);
    colors = signalColors();
    limitsHz = [0 0.4];
    selected = frequencyHz >= limitsHz(1) & frequencyHz <= limitsHz(2);
    positive = referencePower(selected, 1:2);
    positive = positive(positive > 0);
    yLimits = [min(positive) / 3, max(positive) * 3];

    set(ax, YScale="log");
    ylim(ax, yLimits);
    xlim(ax, limitsHz);
    hold(ax, "on");
    plot(ax, frequencyHz(selected), referencePower(selected, 1), Color=colors(1, :), LineWidth=1.5, DisplayName="MAP median");
    plot(ax, frequencyHz(selected), referencePower(selected, 2), Color=colors(2, :), LineWidth=1.5, DisplayName="CO_2 median");

    for lineIndex = 1:height(plan)
        row = plan.Bin(lineIndex) + 1;
        f0 = plan.FrequencyHz(lineIndex);

        if plan.Type(lineIndex) == "MAP" || plan.Type(lineIndex) == "shared"
            plot(ax, f0, referencePower(row, 1), "^", MarkerFaceColor=colors(1, :), MarkerEdgeColor="k", ...
                MarkerSize=10, HandleVisibility="off");
        end
        if plan.Type(lineIndex) == "CO2" || plan.Type(lineIndex) == "shared"
            plot(ax, f0, referencePower(row, 2), "^", MarkerFaceColor=colors(2, :), MarkerEdgeColor="k", ...
                MarkerSize=10, HandleVisibility="off");
        end
        if plan.Type(lineIndex) == "shared"
            labelY = 6 * sqrt(referencePower(row, 1) * referencePower(row, 2));
            text(ax, f0, labelY, "shared", HorizontalAlignment="center", FontName="Arial", FontSize=11);
        end
    end

    bandTints(ax, edgesHz, names, yLimits);
    legend(ax, Location="northeast");
    formatAxes(ax, "Frequency (Hz)", "PSD (mmHg^2/Hz)");
end
