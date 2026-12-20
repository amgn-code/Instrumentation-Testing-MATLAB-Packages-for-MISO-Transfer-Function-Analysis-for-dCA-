function bandTints(ax, edgesHz, names, yLimits)
    % bandTints Light background bands with the band name, drawn behind the data.
    % Call it after the data and the axis limits are set.
    if isempty(yLimits)
        yLimits = ylim(ax);
        ylim(ax, yLimits);
    end

    wasHeld = ishold(ax);
    hold(ax, "on");
    tints = [
        230 241 251;       % VVLF
        234 243 222;       % VLF
        250 238 218;       % LF
        251 234 240        % HF
    ] / 255;
    bandCount = numel(names);
    tintHandles = gobjects(bandCount, 1);

    for bandIndex = 1:bandCount
        tintHandles(bandIndex) = fill(ax, ...
            [edgesHz(bandIndex) edgesHz(bandIndex + 1) edgesHz(bandIndex + 1) edgesHz(bandIndex)], ...
            yLimits([1 1 2 2]), tints(bandIndex, :), EdgeColor="none");
        tintHandles(bandIndex).Annotation.LegendInformation.IconDisplayStyle = "off";
    end

    for bandIndex = 1:bandCount
        text(ax, mean(edgesHz(bandIndex:bandIndex + 1)), yLimits(2), names(bandIndex), ...
            HorizontalAlignment="center", VerticalAlignment="top", FontName="Arial", FontSize=10, ...
            Color=[0.35 0.35 0.35], HandleVisibility="off");
    end

    uistack(tintHandles, "bottom");
    if ~wasHeld
        hold(ax, "off");
    end
end
