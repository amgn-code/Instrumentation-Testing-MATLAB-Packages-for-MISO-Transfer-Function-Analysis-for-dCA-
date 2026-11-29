function exportFigure(fig, filename, resolution)
    % exportFigure Save an existing figure without redrawing or displaying it.
    arguments
        fig (1,1) matlab.ui.Figure
        filename (1,1) string
        resolution (1,1) double {mustBePositive}
    end

    exportgraphics(fig, filename, Resolution=resolution);
end
