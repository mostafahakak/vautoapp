// import 'package:business/business.dart';
// import 'package:domain/domain.dart';

import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/domain/data/course.dart';
import 'package:volvo/domain/data/exam.dart';
import 'package:volvo/domain/data/info.dart';

bool useIsSendRequestLoading() =>
    useSelector<bool>((state) => state.userRequests.isLoadingSendRequest);

Info useStudentData() =>
    useSelector<Info>((state) => state.userRequests.data.data.info);

List<Course> useCoursesList() =>
    useSelector<List<Course>>((state) => state.userRequests.data.data.courses);

List<Exam> useExamsList() =>
    useSelector<List<Exam>>((state) => state.userRequests.data.data.exams);

// List<Session> useSessionList() => useSelector<List<Session>>(
//     (state) => state.userRequests.data.data.);


// bool useIsAddMeterRequestListLoading() => useSelector<bool>(
//     (state) => state.userRequests.isLoadingGetUserAddMeterRequests);

// bool useIsCancelAddMeterRequestLoading() =>
//     useSelector<bool>((state) => state.userRequests.isLoadingCancelRequest);

// String useNationalIdImage() =>
//     useSelector<String>((state) => state.userRequests.image);

// ListResponseAddMeterRequests useUserAddMeterRequestList() =>
//     useSelector<ListResponseAddMeterRequests>(
//         (state) => state.userRequests.userAddMeterRequestsList);
