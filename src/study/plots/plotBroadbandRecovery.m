function figures = plotBroadbandRecovery(results, couplingSweep, referenceConditionId, ...
        participantPsd, bandNames, bandEdgesHz, target)
    % plotBroadbandRecovery Visual summaries of the four sweeps and shared reference.
    % Recovery arrays are indexed by bin (or band), pathway (MAP, CO2), and
    % estimator (SISO, MISO). Each couplingSweep row links a displayed grid
    % cell to a simulated condition by ConditionId.
    arguments
        results struct
        couplingSweep table
        referenceConditionId (1,1) double {mustBePositive, mustBeInteger}
        participantPsd (:,3) double
        bandNames (:,1) string
        bandEdgesHz (:,1) double
        target (1,1) struct
    end

    reference = results(referenceConditionId);
    figures.frequencyMAE = plotFrequencyErrors(results, couplingSweep, reference, bandNames, bandEdgesHz);
    figures.sweepSpillover = plotSweepSpillover(results, couplingSweep, reference, bandNames, bandEdgesHz);

    for bandIndex = 1:numel(bandNames)
        band = bandNames(bandIndex);
        bandSweep = couplingSweep(couplingSweep.SweepBand == band, :);
        figures.(band + "GainHeatmap") = plotBandHeatmap(results, bandSweep, band, bandIndex, ...
            "bandGainMAE", "Gain MAE (%/mmHg)");
        figures.(band + "PhaseHeatmap") = plotBandHeatmap(results, bandSweep, band, bandIndex, ...
            "bandPhaseMAE", "Phase MAE (deg)");
    end

    figures.referenceResponse = plotReferenceResponses(reference, target, bandNames, bandEdgesHz);
    figures.referenceImpulse = plotReferenceImpulse(reference.impulse);
    figures.powerSpectra = plotPowerComparison(reference, participantPsd, bandEdgesHz);
    figures.outputCoherence = plotReferenceCoherence(reference, bandEdgesHz);
end

function fig = plotFrequencyErrors(results, sweep, reference, bandNames, bandEdgesHz)
    [fig, layout] = newFigure("Transfer-function recovery", "Mean absolute error by Welch bin", 2, 2);
    subtitle(layout, "Solid segments average the conditions in each band’s sweep. Dashed curves show the shared reference.");

    frequencyHz = reference.frequencyHz;
    metricFields = ["gainMAE", "phaseMAE"];
    metricLabels = ["Gain MAE (%/mmHg)", "Phase MAE (deg)"];
    pathways = ["MAP to CBV", "EtCO_2 to CBV"];
    models = ["SISO", "MISO"];
    colors = modelColors();

    for pathwayIndex = 1:2
        for metricIndex = 1:2
            field = metricFields(metricIndex);
            referenceError = reference.(field);
            ax = nexttile(layout, (pathwayIndex - 1) * 2 + metricIndex);
            hold(ax, "on");
            for bandIndex = 1:numel(bandNames)
                bandRows = sweep.SweepBand == bandNames(bandIndex);
                conditionIds = unique(sweep.ConditionId(bandRows), "stable");
                inBand = frequencyHz >= bandEdgesHz(bandIndex) & frequencyHz < bandEdgesHz(bandIndex + 1);

                % Reused conditions (such as zero coherence) get one vote per band.
                bandErrors = cat(4, results(conditionIds).(field));
                sweepError = mean(bandErrors, 4, "omitnan");
                for methodIndex = 1:2
                    line = plot(ax, frequencyHz(inBand), sweepError(inBand, pathwayIndex, methodIndex), ...
                        "-o", Color=colors(methodIndex,:), LineWidth=1.5, MarkerSize=3, ...
                        DisplayName=models(methodIndex) + " sweep");
                    if bandIndex > 1
                        line.HandleVisibility = "off";
                    end
                end
            end
            for methodIndex = 1:2
                plot(ax, frequencyHz, referenceError(:, pathwayIndex, methodIndex), "--", ...
                    Color=colors(methodIndex,:), LineWidth=1.2, DisplayName=models(methodIndex) + " reference");
            end
            title(ax, pathways(pathwayIndex), Interpreter="tex");
            formatAxes(ax, "Frequency (Hz)", metricLabels(metricIndex));
            xlim(ax, bandEdgesHz([1 end]).');
            bandTints(ax, bandEdgesHz, bandNames, []);
        end
    end
    sharedLegend = legend(ax, Orientation="horizontal");
    sharedLegend.Layout.Tile = "south";
end

function fig = plotSweepSpillover(results, sweep, reference, bandNames, bandEdgesHz)
    [fig, layout] = newFigure("Supplementary recovery", "Full-frequency response to each band sweep", numel(bandNames), 2);
    subtitle(layout, "Shading marks the swept band. Positive SISO minus MISO MAE favors MISO.");
    metricFields = ["gainMAE", "phaseMAE"];
    metricLabels = ["Gain MAE difference (%/mmHg)", "Phase MAE difference (deg)"];
    pathways = ["MAP to CBv", "EtCO_2 to CBv"];
    colors = signalColors();
    frequencyHz = reference.frequencyHz;

    for bandIndex = 1:numel(bandNames)
        bandRows = sweep.SweepBand == bandNames(bandIndex);
        conditionIds = unique(sweep.ConditionId(bandRows), "stable");
        for metricIndex = 1:2
            % Give each distinct physical condition equal weight across the full frequency range.
            errors = cat(4, results(conditionIds).(metricFields(metricIndex)));
            difference = mean(errors(:, :, 1, :) - errors(:, :, 2, :), 4, "omitnan");
            ax = nexttile(layout, (bandIndex - 1) * 2 + metricIndex);
            hold(ax, "on");
            for pathwayIndex = 1:2
                plot(ax, frequencyHz, difference(:, pathwayIndex), "-o", ...
                    Color=colors(pathwayIndex,:), MarkerSize=3, DisplayName=pathways(pathwayIndex));
            end
            yline(ax, 0, "--", Color=[0.45 0.45 0.45], HandleVisibility="off");
            title(ax, bandNames(bandIndex) + " sweep");
            formatAxes(ax, "Frequency (Hz)", metricLabels(metricIndex));
            xlim(ax, bandEdgesHz([1 end]).');
            limits = ylim(ax);
            ylim(ax, limits);
            edges = bandEdgesHz(bandIndex:bandIndex + 1);
            shade = patch(ax, edges([1 2 2 1]), limits([1 1 2 2]), [0.88 0.91 0.95], ...
                EdgeColor="none", HandleVisibility="off");
            uistack(shade, "bottom");
        end
    end
    sharedLegend = legend(ax, Orientation="horizontal");
    sharedLegend.Layout.Tile = "south";
end

function fig = plotBandHeatmap(results, sweep, band, bandIndex, metricField, metricLabel)
    [fig, layout] = newFigure(band + " coupling sweep", metricLabel, 2, 2);
    subtitle(layout, "Coherence and phase labels are measurement-based goals for the swept band.");
    coherenceTargets = unique(sweep.MeasuredCoherenceTarget);
    phaseTargets = unique(sweep.MeasuredPhaseDeg(isfinite(sweep.MeasuredPhaseDeg)));
    if isempty(phaseTargets)
        phaseTargets = NaN;
    end
    errors = NaN(numel(phaseTargets), numel(coherenceTargets), 2, 2);

    for row = 1:height(sweep)
        coherenceIndex = find(coherenceTargets == sweep.MeasuredCoherenceTarget(row), 1);
        % A zero-coherence condition is independent of the displayed phase goal.
        if sweep.PrescribedCoherenceLevel(row) == 0 && ~isfinite(sweep.MeasuredPhaseDeg(row))
            phaseIndex = 1:numel(phaseTargets);
        else
            phaseIndex = find(phaseTargets == sweep.MeasuredPhaseDeg(row), 1);
        end
        conditionErrors = results(sweep.ConditionId(row)).(metricField);
        errors(phaseIndex, coherenceIndex, :, :) = repmat(conditionErrors(bandIndex, :, :), ...
            numel(phaseIndex), 1, 1, 1);
    end

    % Apply a common color scale to all four panels in this band and metric.
    upperLimit = max(errors, [], "all", "omitnan");
    if ~isfinite(upperLimit) || upperLimit <= 0
        upperLimit = 1;
    end
    coherenceLabels = compose("%.3g", coherenceTargets);
    phaseLabels = compose("%.1f", phaseTargets);
    phaseLabels(isnan(phaseTargets)) = "Undefined";
    pathways = ["MAP to CBV", "EtCO_2 to CBV"];
    models = ["SISO", "MISO"];
    colormap(fig, parula);

    for methodIndex = 1:2
        for pathwayIndex = 1:2
            ax = nexttile(layout, (methodIndex - 1) * 2 + pathwayIndex);
            imageData = errors(:, :, pathwayIndex, methodIndex);
            image = imagesc(ax, imageData);
            image.AlphaData = isfinite(imageData);
            clim(ax, [0 upperLimit]);
            title(ax, models(methodIndex) + " — " + pathways(pathwayIndex), Interpreter="tex");
            formatAxes(ax, "Measured coherence goal", "Relative phase target (deg)");
            set(ax, YDir="normal", Color=[0.93 0.93 0.93]);
            grid(ax, "off");
            xticks(ax, 1:numel(coherenceLabels));
            xticklabels(ax, coherenceLabels);
            yticks(ax, 1:numel(phaseLabels));
            yticklabels(ax, phaseLabels);
        end
    end
    colorScale = colorbar(ax);
    colorScale.Layout.Tile = "east";
    colorScale.Label.String = metricLabel;
end

function fig = plotReferenceResponses(reference, target, bandNames, bandEdgesHz)
    [fig, layout] = newFigure("Shared reference condition", "Transfer functions", 2, 2);
    subtitle(layout, "Median and interquartile range across realizations, with the analytical target");
    frequencyHz = reference.frequencyHz;
    pathways = ["mapCbv", "co2Cbv"];
    pathwayLabels = ["MAP to CBV", "EtCO_2 to CBV"];
    metricLabels = ["Gain (%/mmHg)", "Phase (deg)"];

    for pathwayIndex = 1:2
        response = target.(pathways(pathwayIndex)).complexFunction(frequencyHz);
        targetResponses = [abs(response), rad2deg(angle(response))];
        for metricIndex = 1:2
            ax = nexttile(layout, (pathwayIndex - 1) * 2 + metricIndex);
            hold(ax, "on");
            % Phase medians and quartiles share the analytical target's branch.
            if metricIndex == 1
                center = reference.frequencyGainMedian(:, pathwayIndex, :);
                lower = reference.frequencyGainQ1(:, pathwayIndex, :);
                upper = reference.frequencyGainQ3(:, pathwayIndex, :);
            else
                center = reference.frequencyPhaseMedian(:, pathwayIndex, :);
                lower = reference.frequencyPhaseQ1(:, pathwayIndex, :);
                upper = reference.frequencyPhaseQ3(:, pathwayIndex, :);
            end
            plotResponseInterval(ax, frequencyHz, targetResponses(:, metricIndex), center, lower, upper);
            title(ax, pathwayLabels(pathwayIndex), Interpreter="tex");
            formatAxes(ax, "Frequency (Hz)", metricLabels(metricIndex));
            xlim(ax, bandEdgesHz([1 end]).');
            bandTints(ax, bandEdgesHz, bandNames, []);
        end
    end
    sharedLegend = legend(ax, Orientation="horizontal");
    sharedLegend.Layout.Tile = "south";
end

function fig = plotReferenceImpulse(impulse)
    [fig, layout] = newFigure("Shared reference condition", "Band-limited impulse responses", 2, 2);
    subtitle(layout, "Median and interquartile range across realizations, with mean absolute error by lag");
    pathwayLabels = ["MAP to CBV", "EtCO_2 to CBV"];
    models = ["SISO", "MISO"];
    colors = modelColors();
    lagSeconds = impulse.lagSeconds;

    for pathwayIndex = 1:2
        responseAxes = nexttile(layout, (pathwayIndex - 1) * 2 + 1);
        hold(responseAxes, "on");
        plotResponseInterval(responseAxes, lagSeconds, impulse.target(:, pathwayIndex), ...
            impulse.median(:, pathwayIndex, :), impulse.q1(:, pathwayIndex, :), impulse.q3(:, pathwayIndex, :));
        xline(responseAxes, 0, Color=[0.8 0.8 0.8], HandleVisibility="off");
        title(responseAxes, pathwayLabels(pathwayIndex), Interpreter="tex");
        formatAxes(responseAxes, "Lag (s)", "Response (%/(mmHg·s))");
        xlim(responseAxes, [lagSeconds(1) lagSeconds(end)]);
        legend(responseAxes, Location="best");

        errorAxes = nexttile(layout, (pathwayIndex - 1) * 2 + 2);
        hold(errorAxes, "on");
        for methodIndex = 1:2
            plot(errorAxes, lagSeconds, impulse.mae(:, pathwayIndex, methodIndex), ...
                Color=colors(methodIndex,:), LineWidth=1.5, DisplayName=models(methodIndex));
        end
        xline(errorAxes, 0, Color=[0.8 0.8 0.8], HandleVisibility="off");
        title(errorAxes, pathwayLabels(pathwayIndex), Interpreter="tex");
        formatAxes(errorAxes, "Lag (s)", "Response MAE (%/(mmHg·s))");
        xlim(errorAxes, [lagSeconds(1) lagSeconds(end)]);
        legend(errorAxes, Location="best");
    end
end

function plotResponseInterval(ax, x, target, center, lower, upper)
    models = ["SISO", "MISO"];
    colors = modelColors();
    for methodIndex = 1:2
        shadeBounds(ax, x, lower(:, 1, methodIndex), upper(:, 1, methodIndex), colors(methodIndex,:));
    end
    plot(ax, x, target, "k--", LineWidth=1.4, DisplayName="Analytical target");
    for methodIndex = 1:2
        plot(ax, x, center(:, 1, methodIndex), Color=colors(methodIndex,:), LineWidth=1.5, ...
            DisplayName=models(methodIndex));
    end
end

function fig = plotPowerComparison(reference, participantPsd, bandEdgesHz)
    [fig, layout] = newFigure("Power spectra", "Participant recordings and the shared simulated reference", 1, 3);
    subtitle(layout, "Median power at each Welch bin");
    signalLabels = ["MAP", "EtCO_2", "CBV"];
    units = ["PSD (mmHg^2/Hz)", "PSD (mmHg^2/Hz)", "PSD (%^2/Hz)"];
    colors = signalColors();
    frequencyHz = reference.frequencyHz;

    for signalIndex = 1:3
        ax = nexttile(layout, signalIndex);
        hold(ax, "on");
        semilogy(ax, frequencyHz, participantPsd(:, signalIndex), "k--", ...
            LineWidth=1.4, DisplayName="Participant median");
        semilogy(ax, frequencyHz, reference.psd(:, signalIndex), Color=colors(signalIndex,:), ...
            LineWidth=1.5, DisplayName="Simulated median");
        set(ax, YScale="log");
        title(ax, signalLabels(signalIndex), Interpreter="tex");
        formatAxes(ax, "Frequency (Hz)", units(signalIndex));
        xlim(ax, bandEdgesHz([1 end]).');
        legend(ax, Location="best");
    end
end

function fig = plotReferenceCoherence(reference, bandEdgesHz)
    [fig, layout] = newFigure("Shared reference condition", "Output coherence", 1, 3);
    subtitle(layout, "Median and interquartile range across realizations");
    frequencyHz = reference.frequencyHz;
    coherence = reference.outputCoherence;
    pathwayLabels = ["MAP to CBV", "EtCO_2 to CBV", "Both inputs to CBV"];
    colors = modelColors();
    coherenceLabels = ["Ordinary", "Partial", "Multiple"];

    for panel = 1:3
        ax = nexttile(layout);
        hold(ax, "on");
        if panel < 3
            columns = 2 * panel - 1:2 * panel;
            labels = coherenceLabels(1:2);
            lineColors = colors;
        else
            columns = 5;
            labels = coherenceLabels(3);
            lineColors = [0.15 0.15 0.15];
        end
        for lineIndex = 1:numel(columns)
            column = columns(lineIndex);
            color = lineColors(lineIndex, :);
            shadeBounds(ax, frequencyHz, coherence.q1(:, column), coherence.q3(:, column), color);
            plot(ax, frequencyHz, coherence.median(:, column), Color=color, ...
                LineWidth=1.5, DisplayName=labels(lineIndex));
        end
        title(ax, pathwayLabels(panel), Interpreter="tex");
        formatAxes(ax, "Frequency (Hz)", "Coherence");
        xlim(ax, bandEdgesHz([1 end]).');
        ylim(ax, [0 1]);
        legend(ax, Location="best");
    end
end
