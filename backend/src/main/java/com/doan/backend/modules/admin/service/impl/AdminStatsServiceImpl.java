package com.doan.backend.modules.admin.service.impl;

import com.doan.backend.modules.admin.dto.response.DashboardStatsResponse;
import com.doan.backend.modules.admin.service.AdminStatsService;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.registration.repository.RegistrationRepository;
import com.doan.backend.modules.topic.repository.TopicRepository;
import com.doan.backend.modules.user.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AdminStatsServiceImpl implements AdminStatsService {

    private final UserRepository userRepository;
    private final CourseRepository courseRepository;
    private final TopicRepository topicRepository;
    private final RegistrationRepository registrationRepository;
    private final GroupRepository groupRepository;

    @Override
    @Transactional(readOnly = true)
    public DashboardStatsResponse getDashboardStats() {
        long students = userRepository.countByRole(com.doan.backend.common.enums.Role.STUDENT);
        long lecturers = userRepository.countByRole(com.doan.backend.common.enums.Role.LECTURER);
        long activeCourses = courseRepository.countActive();
        long totalTopics = topicRepository.countTotal();
        long pendingRegistrations = registrationRepository.countPending();
        long totalGroups = groupRepository.count();
        long registeredGroups = groupRepository.countByStatus("registered");

        return DashboardStatsResponse.builder()
                .students(students)
                .lecturers(lecturers)
                .activeCourses(activeCourses)
                .totalTopics(totalTopics)
                .pendingRegistrations(pendingRegistrations)
                .totalGroups(totalGroups)
                .registeredGroups(registeredGroups)
                .build();
    }
}
