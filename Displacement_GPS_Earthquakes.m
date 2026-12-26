%% Simulating surface displacement caused by possible earthquake, based on 
% script okada85

clear;
clc;


%% Geographic Information

Station_A = [0, 0];
Station_B = [1000, -500];
Station_C = [500, 500];

Stations = [Station_A; Station_B; Station_C];
Stations_labels = {'Station A', 'Station B', 'Station C'};

%% Displacement Modelling

% Modelling grid (East, North)
e = linspace(-2000,2000,401);
n = linspace(-2000,2000,401);
[E,N] = meshgrid(e,n);      

% Omit stations outside the displayed grid instead of silently snapping them.
if any(~isfinite(Stations(:)))
    error('GPSplots:InvalidStation', 'Station coordinates must be finite.');
end
inMap = Stations(:,1) >= min(e) & Stations(:,1) <= max(e) & ...
        Stations(:,2) >= min(n) & Stations(:,2) <= max(n);
if any(~inMap)
    warning('GPSplots:StationOutsideMap', ...
        '%d station(s) omitted from the displayed map. Expand the map bounds to plot them.', nnz(~inMap));
    Stations = Stations(inMap,:);
    Stations_labels = Stations_labels(inMap);
end

% Fault Geometry (Near-Horizontal Slip) - Refer to Okada's paper for more
% details about these parameters.
DEPTH = 2000;
STRIKE = -330;            
DIP = 5;
RAKE = -45;
LENGTH = 3000;
WIDTH = 2500;
SLIP = 0.2;
OPEN = -0.1;

% Surface Projection of fault limit - for plots
x1 = (WIDTH/2)*cos(DIP*pi/180)*[-1,1,1,-1,-1];
y1 = (LENGTH/2)*[-1,-1,1,1,-1];
z1 = (100)*[1,1,1,1,1];

for ii=1:5
   angle = -STRIKE*pi/180;
   A = [cos(angle), -sin(angle); sin(angle), cos(angle)]*[x1(ii);y1(ii)];
   x1(ii) = A(1);
   y1(ii) = A(2);
end
     
% Calculating Displacements using Okada's equation

[uE,uN,uZ] = okada85(E,N,DEPTH,STRIKE,DIP,LENGTH,WIDTH,RAKE,SLIP,OPEN);

% Converting to centimeters
uE = 100*uE;
uN = 100*uN;
uZ = 100*uZ;

%% Eastward displacement
figure('Position', [200, 0, 720, 720])
hold on
box on
axis equal  % Enforce equal scaling for geographic data
grid on
contourf(E, N, uE, 101, 'LineStyle', 'none', 'HandleVisibility', 'off') % displacement in cm
if ~isempty(Stations)
    scatter(Stations(:,1), Stations(:,2), 100, 'k', 'filled', ...
        'DisplayName', 'Stations') % Overlay station locations
end
plot(x1,y1,'--','Color','k','LineWidth',2,...
    'DisplayName', 'Fault projection') % Fault projection in surface

% Colorbar with label
cmocean('balance')  % Good for signed data (diverging)
colorMax = max(1, ceil(max(abs(uE(:)))));
clim(colorMax*[-1, 1])
hcb = colorbar;
hcb.Label.String = 'Eastward displacement (cm)';
hcb.Label.FontSize = 16;

% Labels and title
title('Surface Eastward Displacement', 'FontSize', 18, 'FontName', 'Helvetica')
xlabel('Easting (m)')
ylabel('Northing (m)')

% Axis limits and tickmarks
xlim([min(e), max(e)])
ylim([min(n), max(n)])
xticks(min(e):1000:max(e))
yticks(min(n):1000:max(n))

% Annotations 
dx = -100; % offset X
dy = 0; % offset Y

% Add station labels
for ii = 1:length(Stations_labels)
    text(Stations(ii,1) + dx, Stations(ii,2) + dy, Stations_labels{ii}, ...
         'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'right')
end

% Legend and font type/size
legend('Location','northeast')
set(findall(gcf, '-property', 'FontName'), 'FontName', 'Helvetica', 'Fontsize', 16)
exportgraphics(gcf, '01a_Displacement_Eastward.png', 'Resolution',400);

%% Northward displacement
figure('Position', [200, 0, 720, 720])
hold on
box on
axis equal  % Enforce equal scaling for geographic data
grid on
contourf(E, N, uN, 101, 'LineStyle', 'none', 'HandleVisibility', 'off') % displacement in cm
cmocean('balance')  % Good for signed data (diverging)
if ~isempty(Stations)
    scatter(Stations(:,1), Stations(:,2), 100, 'k', 'filled', ...
        'DisplayName', 'Stations') % Overlay station locations
end
plot(x1,y1,'--','Color','k','LineWidth',2,...
    'DisplayName', 'Fault projection') % Fault projection in surface

% Colorbar with label
colorMax = max(1, ceil(max(abs(uN(:)))));
clim(colorMax*[-1, 1])
hcb = colorbar;
hcb.Label.String = 'Northward displacement (cm)';
hcb.Label.FontSize = 16;

% Labels and title
title('Surface Northward Displacement', 'FontSize', 18, 'FontName', 'Helvetica')
xlabel('Easting (m)')
ylabel('Northing (m)')

% Axis limits and tickmarks
xlim([min(e), max(e)])
ylim([min(n), max(n)])
xticks(min(e):1000:max(e))
yticks(min(n):1000:max(n))

% Annotations 
dx = -100; % offset X
dy = 0; % offset Y

% Add station labels
for ii = 1:length(Stations_labels)
    text(Stations(ii,1) + dx, Stations(ii,2) + dy, Stations_labels{ii}, ...
         'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'right')
end

% Legend and font type/size
legend('Location','northeast')
set(findall(gcf, '-property', 'FontName'), 'FontName', 'Helvetica', 'Fontsize', 16)
exportgraphics(gcf, '01b_Displacement_Northwards.png', 'Resolution',400);

%% Vertical displacement
figure('Position', [200, 0, 720, 720])
hold on
box on
axis equal  % Enforce equal scaling for geographic data
grid on
contourf(E, N, uZ, 101, 'LineStyle', 'none', 'HandleVisibility', 'off') % displacement in cm
cmocean('balance')  % Good for signed data (diverging)
if ~isempty(Stations)
    scatter(Stations(:,1), Stations(:,2), 100, 'k', 'filled', ...
        'DisplayName', 'Stations') % Overlay station locations
end
plot(x1,y1,'--','Color','k','LineWidth',2,...
    'DisplayName', 'Fault projection') % Fault projection in surface

% Colorbar with label
colorMax = max(1, ceil(max(abs(uZ(:)))));
clim(colorMax*[-1, 1])
hcb = colorbar;
hcb.Label.String = 'Vertical displacement (cm)';
hcb.Label.FontSize = 16;

% Labels and title
title('Surface Vertical Displacement', 'FontSize', 18, 'FontName', 'Helvetica')
xlabel('Easting (m)')
ylabel('Northing (m)')

% Axis limits and tickmarks
xlim([min(e), max(e)])
ylim([min(n), max(n)])
xticks(min(e):1000:max(e))
yticks(min(n):1000:max(n))

% Annotations 
dx = -100; % offset X
dy = 0; % offset Y

% Add station labels
for ii = 1:length(Stations_labels)
    text(Stations(ii,1) + dx, Stations(ii,2) + dy, Stations_labels{ii}, ...
         'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'right')
end

% Legend and font type/size
legend('Location','northeast')
set(findall(gcf, '-property', 'FontName'), 'FontName', 'Helvetica', 'Fontsize', 16)
exportgraphics(gcf, '01c_Displacement_Vertical.png', 'Resolution',400);



%% Displaying Results - Quiver Plot

dec = 20;  % Subsampling step for vectors

figure('Position', [200, 0, 720, 720])
hold on
box on
axis equal
grid on

% Plot filled contour of vertical displacement 
contourf(E, N, uZ, 100, 'LineStyle', 'none', ...
    'HandleVisibility', 'off')  % Do not show in legend

% Overlay quiver arrows for horizontal displacement
Scale_factor = 50;  % Adjust as needed
quiver( ...
    E(1:dec:end, 1:dec:end), ...
    N(1:dec:end, 1:dec:end), ...
    Scale_factor*uE(1:dec:end,1:dec:end), ...
    Scale_factor*uN(1:dec:end,1:dec:end), ...
    'color', [1, 0.5, 0], 'LineWidth', 1, 'AutoScale', false, ...
    'DisplayName', 'Horizontal displacement' ...
)

% Arrow reference scale (manual position)
ref_mag = 10;  % in cm
arrow_pos = [min(e)+200, min(n)+200];  % [x, y] position of scale arrow base

% Define background box dimensions (adjust to fit arrow + text)
box_padding = 100;  % space around arrow
box_width = 650;  % arrow length + label spacing
box_height = 400;

% Draw background rectangle behind arrow and text
rectangle('Position', ...
    [arrow_pos(1)-50, arrow_pos(2)-150, box_width, box_height], ...
    'FaceColor', 'white', ...
    'EdgeColor', [0.6 0.6 0.6], ...
    'LineStyle', '-', ...
    'LineWidth', 1, ...
    'Curvature', 0.05)  % slightly rounded corners (optional)


% Draw reference arrow
quiver(arrow_pos(1), arrow_pos(2), Scale_factor*ref_mag, 0, ...
    'Color', 'k', 'LineWidth', 2, 'AutoScale', false, ...
    'MaxHeadSize', 1, 'HandleVisibility', 'off')

% Add label
text(arrow_pos(1) + ref_mag, arrow_pos(2)+150, ...
    '10 cm', 'FontSize', 14, 'Color', 'k', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle')

% Plot fault trace
plot(x1, y1, '--', 'Color', 'k', 'LineWidth', 2, ...
    'DisplayName', 'Fault projection')

% Station locations
if ~isempty(Stations)
    scatter(Stations(:,1), Stations(:,2), 100, 'k', 'filled', ...
        'DisplayName', 'Stations')
end

% Colorbar with label
cmocean('balance')  % Good for signed data (diverging)
colorMax = max(1, ceil(max(abs(uZ(:)))));
clim(colorMax*[-1, 1])
hcb = colorbar;
hcb.Label.String = 'Vertical displacement (cm)';
hcb.Label.FontSize = 16;

% Station labels
dx = -100; dy = 0;
for ii = 1:length(Stations_labels)
    text(Stations(ii,1) + dx, Stations(ii,2) + dy, Stations_labels{ii}, ...
         'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'right')
end

% Title and axis labels
title('Surface Displacement Field', 'FontSize', 18, 'FontName', 'Helvetica')
xlabel('Easting (m)')
ylabel('Northing (m)')

% Axis ticks and limits
xlim([min(e), max(e)])
ylim([min(n), max(n)])
xticks(min(e):1000:max(e))
yticks(min(n):1000:max(n))

% Legend
legend('Location', 'northeast')

% Font consistency
set(findall(gcf, '-property', 'FontName'), 'FontName', 'Helvetica', 'FontSize', 16)
exportgraphics(gcf, '02_quiverPlot_fullField.png', 'Resolution',400);

%% Quiver only in stations Stations

% Calculate displacement at each displayed station's actual coordinates.
if isempty(Stations)
    station_uE = zeros(0,1);
    station_uN = zeros(0,1);
else
    [station_uE, station_uN, ~] = okada85(Stations(:,1), Stations(:,2), ...
        DEPTH, STRIKE, DIP, LENGTH, WIDTH, RAKE, SLIP, OPEN);
    station_uE = 100*station_uE;  % m to cm
    station_uN = 100*station_uN;
end

% Start figure
figure('Position', [200, 0, 720, 720])
hold on
box on
axis equal
grid on

% Plot filled contour of vertical displacement 
contourf(E, N, uZ, 100, 'LineStyle', 'none', ...
    'HandleVisibility', 'off')  % Do not show in legend

% Add horizontal displacement vectors at stations
Scale_factor = 500;  % Adjust as needed
for i = 1:size(Stations,1)
    quiver(Stations(i,1), Stations(i,2), Scale_factor*station_uE(i), Scale_factor*station_uN(i), ...
        'color', [1, 0.5, 0], 'LineWidth', 2, 'AutoScale', false,...
        'MaxHeadSize', 2, 'HandleVisibility', 'off') 
end

% Arrow reference scale (manual position)
ref_mag = 1;  % in cm
arrow_pos = [min(e)+200, min(n)+200];  % [x, y] position of scale arrow base

% Define background box dimensions (adjust to fit arrow + text)
box_padding = 100;  % space around arrow
box_width = 650;  % arrow length + label spacing
box_height = 400;

% Draw background rectangle behind arrow and text
rectangle('Position', ...
    [arrow_pos(1)-50, arrow_pos(2)-150, box_width, box_height], ...
    'FaceColor', 'white', ...
    'EdgeColor', [0.6 0.6 0.6], ...
    'LineStyle', '-', ...
    'LineWidth', 1, ...
    'Curvature', 0.05)  % slightly rounded corners (optional)

% Draw reference arrow
quiver(arrow_pos(1), arrow_pos(2), Scale_factor*ref_mag, 0, ...
    'Color', 'k', 'LineWidth', 2, 'AutoScale', false, ...
    'MaxHeadSize', 1, 'HandleVisibility', 'off')

% Add label
text(arrow_pos(1) + ref_mag, arrow_pos(2)+150, ...
    '1 cm', 'FontSize', 14, 'Color', 'k', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle')

% Plot fault trace
plot(x1, y1, '--', 'Color', 'k', 'LineWidth', 2, ...
    'DisplayName', 'Fault projection')

% Station locations
if ~isempty(Stations)
    scatter(Stations(:,1), Stations(:,2), 100, 'k', 'filled', ...
        'DisplayName', 'Stations')
end

% Colorbar with label
cmocean('balance')  % Good for signed data (diverging)
colorMax = max(1, ceil(max(abs(uZ(:)))));
clim(colorMax*[-1, 1])
hcb = colorbar;
hcb.Label.String = 'Vertical displacement (cm)';
hcb.Label.FontSize = 16;

% Station labels
dx = -100; dy = 0;
for ii = 1:length(Stations_labels)
    text(Stations(ii,1) + dx, Stations(ii,2) + dy, Stations_labels{ii}, ...
         'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'right')
end

% Title and axis labels
title('Surface Displacement Field', 'FontSize', 18, 'FontName', 'Helvetica')
xlabel('Easting (m)')
ylabel('Northing (m)')

% Axis ticks and limits
xlim([min(e), max(e)])
ylim([min(n), max(n)])
xticks(min(e):1000:max(e))
yticks(min(n):1000:max(n))

% Legend
legend('Location', 'northeast')

% Font consistency
set(findall(gcf, '-property', 'FontName'), 'FontName', 'Helvetica', 'FontSize', 16)
exportgraphics(gcf, '03_quiverPlot_Stations.png', 'Resolution',400);


