function formatAxes(ax, horizontalLabel, verticalLabel)
    set(ax, FontName="Arial", FontSize=11, LineWidth=0.8, ...
        Color="w", XColor=[0.15 0.15 0.15], YColor=[0.15 0.15 0.15]);
    ax.Title.Color = [0.1 0.1 0.1];
    grid(ax, "on");
    box(ax, "off");
    xlabel(ax, horizontalLabel);
    ylabel(ax, verticalLabel);
end
