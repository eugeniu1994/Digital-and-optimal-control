
load('EquTemp1.mat')
load('EquTemp2.mat')

equ_offset = mean([equ_offset1, equ_offset2]);
save('EquOffset.mat', 'equ_offset')