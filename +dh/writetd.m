%  dhfun(DH.WRITETD, FID, RBEG, REND, TIME, TRIALNO, STIMNO, RESERVED1, RESERVED2);
%
%  Write contents of the TD01 dataset in the file
%
%  arguments:
%
%  FID - file identifier returned by open function
%  RBEG,REND - range of record numbers to write. Records from
%              RBEG to REND will be written inclusively.
%  TIME - 'time' field of TD01 records in nanoseconds
%         (int64 or double array, will be converted to int64; doubles
%         are rounded to the nearest integer)
%  TRIALNO - 'TrialNo' field of TD01 records (converted to int32)
%  STIMNO - 'StimNo' field of TD01 records (converted to int32)
%  RESERVED1, RESERVED2 - 'reserved1' and 'reserved2' fields of TD01
%         records (converted to uint32). Optional, default zeros.
%
%  Remarks:
%
%  File must be opened with write access enabled (modes 'r+' and 'w')
%  for the write operation to succeed.
%
%  The TD01 dataset must already exist in the file. Use dh.createtd
%  to create it first if needed.
function writetd(fid, rbeg, rend, time, trialno, stimno, reserved1, reserved2)

arguments
    fid
    rbeg double {mustBePositive, mustBeInteger}
    rend double {mustBePositive, mustBeInteger}
    time {mustBeVector}
    trialno {mustBeVector}
    stimno {mustBeVector}
    reserved1 = []
    reserved2 = []
end

filename = get_filename(fid);
datasetPath = '/TD01';

expected_length = rend - rbeg + 1;
if isempty(reserved1)
    reserved1 = zeros(expected_length, 1, 'uint32');
end
if isempty(reserved2)
    reserved2 = zeros(expected_length, 1, 'uint32');
end

fields = {time, trialno, stimno, reserved1, reserved2};
names = {'Time', 'TrialNo', 'StimNo', 'Reserved1', 'Reserved2'};
for i = 1:numel(fields)
    if length(fields{i}) ~= expected_length
        error(['dhfun2:dh:writetd:Invalid' names{i} 'Length'], ...
            '%s must have length %d but got %d', upper(names{i}), ...
            expected_length, length(fields{i}));
    end
end

td_data = struct('time', int64(time(:)), ...
    'TrialNo', int32(trialno(:)), ...
    'StimNo', int32(stimno(:)), ...
    'reserved1', uint32(reserved1(:)), ...
    'reserved2', uint32(reserved2(:)));

plist = 'H5P_DEFAULT';
file_id = H5F.open(filename, 'H5F_ACC_RDWR', plist);

try
    dset_id = H5D.open(file_id, datasetPath);

    % Memory datatype matching the TD01 structure of the spec
    mem_type = H5T.create('H5T_COMPOUND', 24);
    H5T.insert(mem_type, 'time', 0, 'H5T_NATIVE_INT64');
    H5T.insert(mem_type, 'TrialNo', 8, 'H5T_NATIVE_INT32');
    H5T.insert(mem_type, 'StimNo', 12, 'H5T_NATIVE_INT32');
    H5T.insert(mem_type, 'reserved1', 16, 'H5T_NATIVE_UINT32');
    H5T.insert(mem_type, 'reserved2', 20, 'H5T_NATIVE_UINT32');

    mem_space = H5S.create_simple(1, expected_length, []);
    file_space = H5D.get_space(dset_id);
    H5S.select_hyperslab(file_space, 'H5S_SELECT_SET', rbeg-1, [], expected_length, []);

    H5D.write(dset_id, mem_type, mem_space, file_space, plist, td_data);

    H5S.close(mem_space);
    H5S.close(file_space);
    H5T.close(mem_type);
    H5D.close(dset_id);
    H5F.close(file_id);
catch ME
    H5F.close(file_id);
    rethrow(ME);
end

end
