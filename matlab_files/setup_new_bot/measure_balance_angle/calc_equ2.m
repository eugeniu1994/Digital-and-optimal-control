
% please run the measurements so that equ_data is in wokspace

data = equ_data.signals.values(equ_data.signals.values > -999);
equ_temp2 = mean(data);
save('EquTemp2.mat', 'equ_temp2')