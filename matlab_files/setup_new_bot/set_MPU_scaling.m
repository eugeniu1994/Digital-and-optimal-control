% Calculates scaling values for use in MinSeg programs
% for help, just run the script without gyro_scale or acc_scale defined

% These values are for MinSeg M2V3.4
gyro_scale = 0;
acc_scale = 0;

error = 0;
values = [0 1 2 3];

if (~exist('gyro_scale','var') || ~exist('acc_scale','var'))
    error = 1;
elseif ( ~ismember(gyro_scale, values) || ~ismember(acc_scale, values))
    error = 1;
end

if (error)
    fprintf('\nERROR: invalid gyro_scale or acc_scale value\n')
    fprintf('Please define gyro_scale and acc_scale as 0,1,2 or 3\n')
    fprintf('See https://www.invensense.com/')
    fprintf('wp-content/uploads/2015/02/MPU-6000-Datasheet1.pdf\n')
else
    gyro_LSB_per_deg_vals = [131, 65.5, 32.8, 16.4];
    acc_LSB_per_g_vals = [2^14, 2^13, 2^12, 2^11];

    gyro_LSB_per_deg = gyro_LSB_per_deg_vals(gyro_scale+1);
    acc_LSB_per_g = acc_LSB_per_g_vals(acc_scale+1);
    
    t_gvals = [250, 500, 1000, 2000];
    t_avals = [2, 4, 8, 16];
    
    fprintf('\nGyroscope limits defined as +/- %ddeg/s\n',...
        t_gvals(gyro_scale+1))
    fprintf('Accelerometer limits defined as +/- %dg\n',...
        t_avals(acc_scale+1))
    
    clear gyro_LSB_per_deg_vals acc_LSB_per_g_vals
    clear t_gvals t_avals
    
    save('GyroAccScaling.mat', 'gyro_LSB_per_deg', 'acc_LSB_per_g')
end

clear error values