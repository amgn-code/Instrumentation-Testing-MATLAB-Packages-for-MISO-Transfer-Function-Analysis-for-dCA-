function plotSweepRecovery(summary, conditions, sweep, filenamePrefix, pathways, runFolder, figureResolution)
    % plotSweepRecovery Show and export the eight VVLF recovery figures for one sweep.
    for pathway = pathways
        for model = ["SISO", "MISO"]
            for metric = ["gain", "phase"]
                fig = plotRecoveryHeatmaps(summary, sweep, pathway, model, metric, conditions);
                fig.Visible = "on";
                drawnow;
                filename = filenamePrefix + "-" + metric + "-" + pathway + "-" + lower(model) + "-strips.png";
                exportFigure(fig, fullfile(runFolder, filename), figureResolution);
            end
        end
    end
end
