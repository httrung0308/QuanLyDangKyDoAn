import type { Page } from "@playwright/test";

type StaffRole = "ADMIN" | "LECTURER";

const course = {
  id: "course-1",
  courseId: "course-1",
  code: "SE401",
  courseCode: "SE401",
  name: "Capstone Project",
  courseName: "Capstone Project",
  semester: "HK2",
  academicYear: "2025-2026",
  faculty: "CNTT",
  status: "active",
  allowCustomTopic: true,
  lecturerCount: 1,
  lecturerIds: ["lecturer-e2e"]
};

const ownedTopic = {
  id: "topic-owned", courseId: course.id, title: "Monitoring platform", difficulty: "medium",
  maxGroups: 3, currentGroups: 1, lecturerId: "lecturer-e2e", isCustom: false, status: "approved"
};
const pendingTopic = {
  id: "topic-pending", courseId: course.id, title: "Student energy insight", difficulty: "medium",
  maxGroups: 1, currentGroups: 0, lecturerId: "lecturer-e2e", isCustom: true,
  proposingGroupName: "Group Alpha", status: "pending"
};

function envelope(data: unknown) {
  return { status: "success", data };
}

function pageOf(items: unknown[]) {
  return { items, page: 0, size: 10, totalElements: items.length, totalPages: 1, hasNext: false, hasPrevious: false };
}

export async function stubStaffApi(page: Page, role: StaffRole) {
  let approved = false;
  let attachments: object[] = [];

  await page.route("http://api.e2e.local/api/v1/**", async (route) => {
    const request = route.request();
    const url = new URL(request.url());
    const path = url.pathname.replace("/api/v1", "");
    const method = request.method();
    const expectedToken = `Bearer e2e-token-${role.toLowerCase()}`;
    const respond = (data: unknown) => route.fulfill({ contentType: "application/json", body: JSON.stringify(envelope(data)) });

    if (request.headers().authorization !== expectedToken) {
      return route.fulfill({ status: 401, body: `Missing E2E bearer token for ${method} ${path}` });
    }

    if (path === "/users/me") return respond({
      id: `${role.toLowerCase()}-e2e`, email: `${role.toLowerCase()}@e2e.local`,
      role, isActive: true, mustChangePassword: false
    });
    if (path === "/staff/dashboard/summary") return respond({
      activeCourses: 1, totalTopics: 2, pendingCustomTopics: approved ? 0 : 1, formingGroups: 1, registeredGroups: 1,
      topicStatusCounts: [{ key: "approved", count: approved ? 2 : 1 }, { key: "pending", count: approved ? 0 : 1 }],
      groupStatusCounts: [], registrationStatusCounts: []
    });
    if (path === "/staff/dashboard/courses") return respond(pageOf([{
      ...course, totalTopics: 2, pendingCustomTopics: approved ? 0 : 1, formingGroups: 1, registeredGroups: 1
    }]));
    if (path === "/admin/dashboard/stats") return respond({
      students: 24, lecturers: 3, activeCourses: 1, totalTopics: 2, pendingRegistrations: 1,
      totalGroups: 2, registeredGroups: 1
    });
    if (path === "/admin/users") return respond(pageOf([]));
    if (path === "/courses" && method === "GET") return respond(pageOf([course]));
    if (path === `/courses/${course.id}`) return respond(course);
    if (path === `/courses/${course.id}/topics`) {
      const topics = url.searchParams.get("status") === "pending"
        ? (approved ? [] : [pendingTopic])
        : [ownedTopic, ...(approved ? [{ ...pendingTopic, status: "approved" }] : [pendingTopic])];
      return respond(pageOf(topics));
    }
    if (path === `/topics/${pendingTopic.id}/approve` && method === "PATCH") {
      approved = true;
      return respond({ ...pendingTopic, status: "approved", attachments: [] });
    }
    if (path === `/topics/${ownedTopic.id}`) return respond({ ...ownedTopic, technologies: [], attachments });
    if (path === `/topics/${ownedTopic.id}/attachments/metadata` && method === "POST") {
      const payload = request.postDataJSON();
      attachments = [{ ...payload, id: "attachment-1", topicId: ownedTopic.id }];
      return respond(attachments[0]);
    }
    if (path === "/topic-attachments/attachment-1" && method === "DELETE") {
      attachments = [];
      return respond(null);
    }
    if (path === `/staff/courses/${course.id}/workflow`) return respond({
      courseId: course.id, courseName: course.name, courseCode: course.code,
      pendingCustomTopics: 1, formingGroups: 1, registeredGroups: 1
    });
    if (path === `/staff/courses/${course.id}/groups`) return respond(pageOf([{
      id: "group-1", name: "Group Alpha", leaderDisplayName: "Lan", status: "registered",
      memberCount: 3, registrationStatus: "pending", topicId: pendingTopic.id, topicTitle: pendingTopic.title
    }]));
    if (path === `/staff/courses/${course.id}/ungrouped-students`) return respond(pageOf([]));
    if (path.includes("/exports/")) return route.fulfill({
      contentType: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      body: "xlsx-smoke"
    });
    return route.fulfill({ status: 404, body: `Unhandled E2E route: ${method} ${path}` });
  });
}

export async function signInAs(page: Page, role: "admin" | "lecturer") {
  await page.goto("/login");
  await page.getByLabel("Email").fill(`${role}@e2e.local`);
  await page.getByLabel("Mật khẩu").fill("SmokePass123!");
  await page.getByRole("button", { name: "Đăng nhập" }).click();
}
