package com.doan.backend.modules.course.mapper;

import com.doan.backend.modules.course.dto.request.CreateCourseRequest;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.dto.response.CourseSummaryResponse;
import com.doan.backend.modules.course.entity.CourseEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Named;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;

@Mapper(componentModel = "spring")
public interface CourseMapper {

    @Mapping(target = "lecturerIds", source = "lecturerIds", qualifiedByName = "setToList")
    CourseResponse toResponse(CourseEntity entity);

    @Mapping(target = "lecturerCount", expression = "java(entity.getLecturerIds() == null ? 0 : entity.getLecturerIds().size())")
    CourseSummaryResponse toSummary(CourseEntity entity);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "status", ignore = true)
    @Mapping(target = "lecturerIds", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    CourseEntity toEntity(CreateCourseRequest request);

    @Named("setToList")
    default List<String> setToList(Set<String> ids) {
        return ids == null ? new ArrayList<>() : new ArrayList<>(ids);
    }
}
