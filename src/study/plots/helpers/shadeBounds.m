function shadeBounds(ax, x, lower, upper, color)
    valid = isfinite(x) & isfinite(lower) & isfinite(upper) & lower <= upper;
    edges = diff([false; valid; false]);
    starts = find(edges == 1);
    stops = find(edges == -1) - 1;
    for segment = 1:numel(starts)
        indices = starts(segment):stops(segment);
        fill(ax, [x(indices); flipud(x(indices))], ...
            [lower(indices); flipud(upper(indices))], color, ...
            FaceAlpha=0.18, EdgeColor="none", HandleVisibility="off");
    end
end
