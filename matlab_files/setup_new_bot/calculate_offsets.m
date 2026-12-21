
gyro_x = squeeze(gyro_x_bias.signals.values);
gyro_y = squeeze(gyro_y_bias.signals.values);
acc_y = squeeze(acc_y_bias.signals.values);
acc_z = squeeze(acc_z_bias.signals.values);

gyro_x_offset = gyro_x(end);
gyro_y_offset = gyro_y(end);
acc_y_offset = acc_y(end);
acc_z_offset = acc_z(end);

clear gyro_x gyro_y acc_y acc_z
clear gyro_x_bias gyro_y_bias acc_y_bias acc_z_bias

save('OffsetData', 'acc_y_offset', 'acc_z_offset', 'gyro_x_offset',...
    'gyro_y_offset')