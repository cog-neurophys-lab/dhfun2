function createtd(fid, numRecords)
%CREATETD Create TD01 dataset in a DAQ-HDF5 file
%
%   CREATETD(FID, NUMRECORDS) creates the TD01 dataset in the specified
%   dh5 file with capacity for NUMRECORDS trial descriptor records. FID is
%   a file identifier returned by dh.open or a filename.
%
%   The TD01 dataset stores one trial descriptor per trial. Each record
%   contains:
%   - time (int64): timestamp in nanoseconds
%   - TrialNo (int32): trial number
%   - StimNo (int32): stimulus number
%   - reserved1 (uint32), reserved2 (uint32): unused
%
%   The dataset is initialized with zeros and must be filled using the
%   dh.writetd function. Its size cannot be changed after creation. This
%   function fails if the TD01 dataset already exists.
%
% Example:
%   dh.createtd('mydata.dh5', 100);  % Create space for 100 trials
%
% See also: dh.writetd, dh.readtd, dh.gettdsize

arguments
    fid
    numRecords double {mustBePositive, mustBeInteger}
end

filename = get_filename(fid);
plist = 'H5P_DEFAULT';
file_id = H5F.open(filename, 'H5F_ACC_RDWR', plist);

try
    if H5L.exists(file_id, 'TD01', plist)
        error('dhfun2:dh:createtd:AlreadyExists', ...
            'TD01 dataset already exists in %s', filename);
    end

    % Compound datatype according to the spec: time (int64) at offset 0,
    % TrialNo (int32) at 8, StimNo (int32) at 12, reserved1 (uint32) at
    % 16, reserved2 (uint32) at 20
    td_type = H5T.create('H5T_COMPOUND', 24);
    H5T.insert(td_type, 'time', 0, 'H5T_STD_I64LE');
    H5T.insert(td_type, 'TrialNo', 8, 'H5T_STD_I32LE');
    H5T.insert(td_type, 'StimNo', 12, 'H5T_STD_I32LE');
    H5T.insert(td_type, 'reserved1', 16, 'H5T_STD_U32LE');
    H5T.insert(td_type, 'reserved2', 20, 'H5T_STD_U32LE');

    dspace = H5S.create_simple(1, numRecords, []);
    dset = H5D.create(file_id, '/TD01', td_type, dspace, plist);

    H5D.close(dset);
    H5S.close(dspace);
    H5T.close(td_type);
    H5F.close(file_id);
catch ME
    H5F.close(file_id);
    rethrow(ME);
end

end
