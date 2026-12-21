
% please run the measurements so that equ_data is in wokspace

data = equ_data.signals.values(equ_data.signals.values > -999);
equ_temp1 = mean(data);
save('EquTemp1.mat', 'equ_temp1')