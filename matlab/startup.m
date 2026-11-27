function startup()
% STARTUP Add project MATLAB directories to the search path.
    rootDir = fileparts(mfilename('fullpath'));
    addpath(genpath(fullfile(rootDir, 'config')));
    addpath(genpath(fullfile(rootDir, 'src')));
    addpath(genpath(fullfile(rootDir, 'experiments')));
    addpath(genpath(fullfile(rootDir, 'plotting')));
    fprintf('SDET AMC Project paths initialized.\n');
end
