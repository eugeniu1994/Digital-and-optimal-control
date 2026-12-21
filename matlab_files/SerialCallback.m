function SerialCallback(source, ~, message_length, line_list)
    % Serial Communication Callback function for real time plotting of MinSeg data

    % first data point should be inf
    signals = read(source, message_length, "single");
    
    % handle mislaignment of data package
    if signals(1) ~= Inf
        % flush the serial until alignment is fixed
        data = signals(1);
        
        counter = 0;
        while data ~= Inf
            data = read(source, 1, "single");
            
            % stop if failing to align the data
            counter = counter+1;
            fprintf("Data miss-alignment, do not close the figure! Trying to solve %d/%d\n",...
                counter, message_length*5)
            if counter >= message_length*5
                fprintf("Communication channel broke. Close the figure and restart the script.\n");
                configureCallback(source, "off")
                return
            end
            
            if data == Inf
                fprintf("SUCCESS! Communication data is now correctly aligned.\n");
            end
        end
        signals(2:message_length) = read(source, message_length-1, "single");
    end
    
    % replace inf with time from matlab
    signals(1) = toc;
    
    % plotting
    for i=1:message_length-1
        line_handle = line_list(i);
        addpoints(line_handle, signals(1), signals(i+1));
    end
    
    drawnow;
end
