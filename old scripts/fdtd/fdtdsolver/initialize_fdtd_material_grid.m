disp('Initializing FDTD material grid');

% calculate problem space size based on the object
% locations and boundary conditions


% Array to store material type indices for every cell
% in the problem space. By default, the space is filled
% with air by initializing the array with ones
material_3d_space = ones(nx, ny, nz);

% Create the 3D objects in the problem space by
% assigning indices of material types in the cells
% to material_3d_space


% Material component arrays for a problem space
% composed of (nx, ny, nz) cells
epsrx = ones(nx, nyp1, nzp1);
epsry = ones(nxp1, ny, nzp1);
epsrz = ones(nxp1, nyp1, nz);
murx = ones(nxp1, ny, nz);
mury = ones(nx, nyp1, nz);
murz = ones(nx, ny, nzp1);
sigmaex = zeros(nx, nyp1, nzp1);
sigmaey = zeros(nxp1, ny, nzp1);
sigmaez = zeros(nxp1, nyp1, nz);
sigmamx = zeros(nxp1, ny, nz);
sigmay = zeros(nx, nyp1, nz);
sigmaz = zeros(nx, ny, nzp1);


