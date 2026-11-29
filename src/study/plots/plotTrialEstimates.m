function fig = plotTrialEstimates(estimates, coherences, target, plan, frequencyHz, edgesHz, names)
    % plotTrialEstimates Recovery at selected lines and coherence spectra for one synthetic recording.
    arguments
        estimates (1,1) struct
        coherences (1,1) struct
        target (1,1) struct
        plan table
        frequencyHz (:,1) double
        edgesHz (:,1) double
        names (:,1) string
    end

    [fig, layout] = newFigure("One synthetic recording", "Recovery and coherences", 3, 6);
    fig.Position(3:4) = [1400 1100];
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP → CBV", "CO_2 → CBV"];
    ownType = ["MAP", "CO2"];
    colors = modelColors();
    frequencyLimitsHz = [0 0.35];
    fitFrequencyHz = frequencyHz(frequencyHz >= edgesHz(1) & frequencyHz < edgesHz(end));
    denseHz = linspace(fitFrequencyHz(1), fitFrequencyHz(end), 400).';

    for row = 1:2
        pathway = pathways(row);
        lineRows = find(plan.Type == ownType(row) | plan.Type == "shared");
        response = target.(pathway).complexFunction(denseHz);

        for column = 1:2
            ax = nexttile(layout, (row - 1) * 6 + (column - 1) * 3 + 1, [1 3]);
            hold(ax, "on");

            if column == 1
                plot(ax, denseHz, abs(response), "k-", LineWidth=1.6, DisplayName="Target");
            else
                wrapped = rad2deg(angle(response));
                wrapped(find(abs(diff(wrapped)) > 180) + 1) = NaN;
                plot(ax, denseHz, wrapped, "k-", LineWidth=1.6, DisplayName="Target");
            end

            for modelIndex = 1:2
                model = ["siso", "miso"];
                values = estimates.(model(modelIndex)).(pathway)(plan.Bin(lineRows) + 1);
                if column == 1
                    shown = abs(values);
                else
                    shown = rad2deg(angle(values));
                end
                if modelIndex == 1
                    plot(ax, plan.FrequencyHz(lineRows), shown, "s", MarkerEdgeColor=colors(1, :), ...
                        MarkerFaceColor="none", MarkerSize=10, LineWidth=1.6, LineStyle="none", DisplayName="SISO");
                else
                    plot(ax, plan.FrequencyHz(lineRows), shown, "o", MarkerEdgeColor=colors(2, :), ...
                        MarkerFaceColor=colors(2, :), MarkerSize=8, LineStyle="none", DisplayName="MISO");
                end
            end

            if column == 1
                title(ax, pathwayLabels(row) + ": gain", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Gain (%/mmHg)");
            else
                title(ax, pathwayLabels(row) + ": wrapped phase", Interpreter="tex");
                formatAxes(ax, "Frequency (Hz)", "Phase (deg)");
                ylim(ax, [-180 180]);
                yticks(ax, -180:90:180);
            end
            xlim(ax, frequencyLimitsHz);
            bandTints(ax, edgesHz, names, []);
            legend(ax, Location="best");
        end
    end

    % Coherences describe the signals, rather than a separate SISO/MISO model.
    coherenceColors = signalColors();
    curveColors = 0.55 * coherenceColors + 0.45;
    selected = frequencyHz >= frequencyLimitsHz(1) & frequencyHz <= frequencyLimitsHz(2);
    coherenceFields = ["ordinaryMap", "ordinaryCo2"; "partialMap", "partialCo2"];
    coherenceLabels = ["MAP–CBv", "CO_2–CBv"; "MAP–CBv | CO_2", "CO_2–CBv | MAP"];
    coherenceTitles = ["Ordinary coherence", "Partial coherence", "Multiple coherence"];

    for panel = 1:3
        ax = nexttile(layout, 13 + (panel - 1) * 2, [1 2]);
        hold(ax, "on");

        if panel <= 2
            for pathwayIndex = 1:2
                spectrum = coherences.(coherenceFields(panel, pathwayIndex));
                plot(ax, frequencyHz(selected), spectrum(selected), "-", ...
                    Color=curveColors(pathwayIndex, :), LineWidth=1, HandleVisibility="off");
                lineRows = find(plan.Type == ownType(pathwayIndex) | plan.Type == "shared");
                values = spectrum(plan.Bin(lineRows) + 1);
                plot(ax, plan.FrequencyHz(lineRows), values, "o", ...
                    Color=coherenceColors(pathwayIndex, :), MarkerFaceColor=coherenceColors(pathwayIndex, :), ...
                    MarkerSize=7, LineStyle="none", DisplayName=coherenceLabels(panel, pathwayIndex));
            end
        else
            plot(ax, frequencyHz(selected), coherences.multiple(selected), "-", ...
                Color=curveColors(3, :), LineWidth=1, HandleVisibility="off");
            values = coherences.multiple(plan.Bin + 1);
            plot(ax, plan.FrequencyHz, values, "o", ...
                Color=coherenceColors(3, :), MarkerFaceColor=coherenceColors(3, :), ...
                MarkerSize=7, LineStyle="none", DisplayName="MAP + CO_2–CBv");
        end

        title(ax, coherenceTitles(panel));
        formatAxes(ax, "Frequency (Hz)", "Magnitude-squared coherence");
        xlim(ax, frequencyLimitsHz);
        ylim(ax, [0 1]);
        yticks(ax, 0:0.25:1);
        bandTints(ax, edgesHz, names, [0 1]);
        legend(ax, Location="best", Interpreter="tex", FontSize=9);
    end
end
