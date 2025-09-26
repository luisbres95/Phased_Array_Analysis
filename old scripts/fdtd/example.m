clear; clc; clear all.
% Sample data
x = 0:0.1:2*pi;
y1 = sin(x);
y2 = cos(x);

% Plot the data and store the handles to the lines
hFig = figure;
hold on;
hLine1 = plot(x, y1, 'DisplayName', 'Sin(x)');
hLine2 = plot(x, y2, 'DisplayName', 'Cos(x)');
hold off;

% Add legend
hLegend = legend;

% Add click callback to legend entries
set(hLegend, 'ItemHitFcn', @(src,evt) toggleVisibility(src, evt, [hLine1, hLine2]));

% Callback function to toggle visibility
function toggleVisibility(src, evt, lines)
    idx = strcmp(evt.Peer.DisplayName, {lines.DisplayName});
    if lines(idx).Visible == "on"
        lines(idx).Visible = "off";
    else
        lines(idx).Visible = "on";
    end
end
