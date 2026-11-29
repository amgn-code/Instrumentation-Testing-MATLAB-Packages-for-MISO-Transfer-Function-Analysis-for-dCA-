function fig = plotSweepCalibration(calibration)
    % plotSweepCalibration MAP–CO2 input coherence and phase error at each shared-frequency bin.
    arguments
        calibration table
    end

    [fig, layout] = newFigure("MAP–CO2 input construction", "Shared-frequency calibration", 1, 2);
    fig.Position(3:4) = [1300 500];
    subtitle(layout, "Medians and IQRs across recordings pooled over target input phases");
    levels = unique(calibration.TargetCoherence);
    coherenceStats = NaN(numel(levels), 3);
    phaseStats = NaN(numel(levels), 3);

    for levelIndex = 1:numel(levels)
        rows = calibration.TargetCoherence == levels(levelIndex);
        realized = calibration.RealizedCoherence(rows);
        coherenceStats(levelIndex, :) = [median(realized), tfa.percentile(realized, 25), tfa.percentile(realized, 75)];

        % With no shared component, target input phase is undefined.
        if levels(levelIndex) > 0
            offset = angle(exp(1i * deg2rad(calibration.RealizedPhaseDeg(rows) - calibration.TargetPhaseDeg(rows))));
            phaseStats(levelIndex, :) = rad2deg([median(offset), tfa.percentile(offset, 25), tfa.percentile(offset, 75)]);
        end
    end

    ax = nexttile(layout, 1);
    hold(ax, "on");
    shadeBounds(ax, levels, coherenceStats(:, 2), coherenceStats(:, 3), [0.00 0.35 0.65]);
    plot(ax, levels, coherenceStats(:, 1), "o-", Color=[0.00 0.35 0.65], MarkerFaceColor=[0.00 0.35 0.65], LineWidth=1.5);
    plot(ax, [0 1], [0 1], "--", Color=[0.3 0.3 0.3]);
    title(ax, "MAP–CO_2 coherence at the shared frequency", Interpreter="tex");
    formatAxes(ax, "Target input coherence", "Estimated input coherence");
    xlim(ax, [0 1]);
    ylim(ax, [0 1]);

    ax = nexttile(layout, 2);
    hold(ax, "on");
    positiveCoherence = levels > 0;
    shadeBounds(ax, levels(positiveCoherence), phaseStats(positiveCoherence, 2), phaseStats(positiveCoherence, 3), [0.80 0.30 0.10]);
    plot(ax, levels(positiveCoherence), phaseStats(positiveCoherence, 1), "o-", ...
        Color=[0.80 0.30 0.10], MarkerFaceColor=[0.80 0.30 0.10], LineWidth=1.5);
    yline(ax, 0, "--", Color=[0.3 0.3 0.3]);
    title(ax, "MAP–CO_2 phase error at the shared frequency", Interpreter="tex");
    formatAxes(ax, "Target input coherence", "Estimated − target input phase (deg)");
    xlim(ax, [0 1]);
    ylim(ax, [-180 180]);
end
