% initialize the MATLAB workspace
clear all.; close all; clc;
% define the problem
define_problem_space_parameters;
% calculate_domain_size;
% initialize_fdtd_material_grid;
define_geometry;
define_sources_and_lumped_elements;
calculate_domain_size;
define_output_parameters;
initialize_fdtd_parameters_and_arrays;
initialize_output_parameters;
calculate_frequency_domain_outputs;
display_frequency_domain_outputs;
% % initialize the problem space and parameters
% initialize_fdtd_material_grid;
% display_problem_space;
% display_material_mesh;
% if run_simulation
%     initialize_fdtd_parameters_and_arrays;
%     initialize_sources_and_lumped_elements;
%     initialize_updating_coefficients;
%     initialize_boundary_conditions;
%     initialize_output_parameters;
%     initialize_display_parameters;
%     % FDTD time marching loop
%     run_fdtd_time_marching_loop;
%     % display simulation results
%     postprocess_and_display_results;
% end







