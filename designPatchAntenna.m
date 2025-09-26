function patch = designPatchAntenna(f0, epsr, h, Z0)
% designCoaxPatch  Designs a rectangular coax-fed microstrip patch (TM10).
%
% USAGE:
%   patch = designCoaxPatch(f0, epsr, h, Z0)
% INPUTS:
%   f0   - center frequency [Hz]
%   epsr - relative permittivity of substrate
%   h    - substrate height (thickness) [m]
%   Z0   - desired input impedance (feed coax) [Ohm], e.g. 50
%
% OUTPUT:
%   patch - struct with fields:
%     W, L, Leff, deltaL, eps_eff, lambda0, k0, R_edge, feedOffset (m from center),
%     Rin_offset (function handle giving input R vs offset), plot produced.
%
% EXAMPLE:
%   p = designCoaxPatch(2.45e9, 4.4, 1.6e-3, 50);
%
% AUTHOR: provided by ChatGPT (approximate analytic model + numeric integration)
% WARNINGS: approximate model. For final designs, validate with EM solver / measurements.

c = 299792458;
lambda0 = c / f0;
k0 = 2*pi / lambda0;

% 1) Width W (approx)
W = (c / (2*f0)) * sqrt(2/(epsr+1));   % classic approximate formula

% 2) effective permittivity eps_eff
eps_eff = (epsr + 1)/2 + (epsr - 1)/2 * (1 + 12*h/W)^(-1/2);

% 3) length extension deltaL (empirical)
F1 = (eps_eff + 0.3)*(W/h + 0.264);
F2 = (eps_eff - 0.258)*(W/h + 0.8);
deltaL = 0.412*h * (F1./F2);

% 4) Effective length and physical length L
Leff = c / (2 * f0 * sqrt(eps_eff));
L = Leff - 2*deltaL;

% 5) compute radiation conductance of one slot numerically
%    we use an approximate integral for the slot conductance (single slot)
%    G1 = (1/(120*pi^2)) * integral_0^pi [ (sin(X cos th)/(cos th))^2 * sin^3 th ] dth
%    (This is an approximate practical expression used in transmission-line treatments.)
X = k0 * W / 2;

integrand = @(th) ( (sin(X.*cos(th))./cos(th)).^2 ) .* (sin(th).^3);
% guard against singularities at cos(th)=0 by handling points numerically
% numerical integration from 0 to pi (exclude singular point at pi/2 handled by integrand)
G1 = (1/(120*pi^2)) * integral(integrand, 0, pi, 'RelTol',1e-6,'AbsTol',1e-12);

% mutual slot conductance G12 is often smaller; include simple approx:
% approximate mutual term (often small) -> use 0.5*G1 as conservative estimate
G12 = 0.5 * G1;

% total radiation conductance of both slots:
G_total = 2*(G1 + G12);   % two radiating slots (two edges along the length)
R_edge = 1 / (2*(G1 + G12)); % input resistance at the radiating edge

% 6) compute feed offset y for desired Z0 using Rin(y)=R_edge * cos^2(pi*y/L)
%    solve for y from 0 (center) to L/2 (edge). We choose positive y measured from center.
if Z0 >= R_edge
    % If desired Z0 >= R_edge, feed must be beyond edge or design different W,L.
    warning('Requested Z0 >= estimated R_edge (%.1f Ohm). Offset formula will produce NaN. Consider resizing patch or using inset feed geometry instead.', R_edge);
    y_offset = NaN;
else
    y_offset = (L/pi) * acos(sqrt(Z0 / R_edge));
end

% Input resistance as function handle vs offset from center (y)
Rin_offset = @(y) R_edge .* (cos(pi*y./L)).^2;

% Package outputs
patch.f0 = f0;
patch.epsr = epsr;
patch.h = h;
patch.W = W;
patch.L = L;
patch.Leff = Leff;
patch.deltaL = deltaL;
patch.eps_eff = eps_eff;
patch.lambda0 = lambda0;
patch.k0 = k0;
patch.G1 = G1;
patch.G12 = G12;
patch.G_total = G_total;
patch.R_edge = R_edge;
patch.feedOffset = y_offset;     % meters from center along length direction
patch.Rin_offset = Rin_offset;

% Display results
fprintf('Design results for f0 = %.3g Hz (%.3g GHz)\n', f0, f0/1e9);
fprintf(' Substrate eps_r = %.3g, h = %.4g m\n', epsr, h);
fprintf(' Width W = %.4g m (%.3f mm)\n', W, W*1e3);
fprintf(' Physical Length L = %.4g m (%.3f mm)\n', L, L*1e3);
fprintf(' Effective Length Leff = %.4g m (%.3f mm), deltaL (each side) = %.4g m\n', Leff, Leff*1e3, deltaL*1e3);
fprintf(' Effective permittivity eps_eff = %.4g\n', eps_eff);
fprintf(' Estimated edge input resistance R_edge = %.2f Ohm\n', R_edge);
if ~isnan(y_offset)
    fprintf(' Feed offset (from center) y = %.4g m (%.3f mm) to get Zin ≈ %.1f Ohm\n', y_offset, y_offset*1e3, Z0);
else
    fprintf(' Feed offset could not be computed: desired Z0 >= R_edge. Consider resizing patch or using inset feed or transformer.\n');
end

% Plot Rin vs offset from center (0 -> L/2)
yvec = linspace(0, L/2, 300);
Rvec = Rin_offset(yvec);

figure('Name','Patch input resistance vs feed offset','NumberTitle','off');
plot(yvec*1e3, Rvec, 'LineWidth', 1.5);
hold on;
if ~isnan(y_offset)
    plot(y_offset*1e3, Z0, 'ro', 'MarkerFaceColor','r');
    text(y_offset*1e3, Z0, sprintf('  y=%.2f mm', y_offset*1e3));
end
xlabel('Feed offset from center y (mm)');
ylabel('Input resistance R_{in}(y) [Ohm]');
title(sprintf('Input resistance along length (L = %.2f mm)', L*1e3));
grid on;

end
