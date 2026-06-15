import {
  DashboardOutlined,
  FolderOpenOutlined,
  LogoutOutlined,
  MenuFoldOutlined,
  MenuUnfoldOutlined,
  TeamOutlined
} from "@ant-design/icons";
import { Button } from "antd";
import { useEffect, useState } from "react";
import { NavLink, Outlet } from "react-router-dom";
import compactLogo from "../../../assets/images/huit-logo.png";
import logo from "../../../assets/images/long_logo.png";
import { logout } from "../../lib/firebase/auth";
import type { StaffRole } from "../../features/auth/types/staff-user";

interface StaffShellProps {
  role: Extract<StaffRole, "admin" | "lecturer">;
}

interface NavigationProps extends StaffShellProps {
  mobile?: boolean;
  onNavigate?: () => void;
}

function StaffNavigation({ role, mobile = false, onNavigate }: NavigationProps) {
  const root = `/${role}`;
  const links = [
    { to: root, icon: <DashboardOutlined />, label: "Tổng quan", end: true },
    { to: `${root}/courses`, icon: <FolderOpenOutlined />, label: "Môn học" },
    ...(role === "admin" ? [{ to: `${root}/lecturers`, icon: <TeamOutlined />, label: "Tài khoản" }] : [])
  ];

  return (
    <nav className="staff-nav" aria-label={mobile ? "Điều hướng CMS trên di động" : "Điều hướng CMS"}>
      <span className="staff-nav-caption">MENU</span>
      {links.map((link) => (
        <NavLink
          className={({ isActive }) => `staff-nav-link${isActive ? " active" : ""}`}
          key={link.to}
          onClick={onNavigate}
          end={link.end}
          to={link.to}
        >
          {link.icon}
          <span className="staff-nav-label">{link.label}</span>
        </NavLink>
      ))}
    </nav>
  );
}

export function StaffShell({ role }: StaffShellProps) {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);
  const roleLabel = role === "admin" ? "Không gian quản trị" : "Không gian giảng viên";

  useEffect(() => {
    if (!mobileOpen) return undefined;
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setMobileOpen(false);
    };
    window.addEventListener("keydown", closeOnEscape);
    return () => window.removeEventListener("keydown", closeOnEscape);
  }, [mobileOpen]);

  return (
    <div className={`staff-shell${collapsed ? " is-collapsed" : ""}`} data-testid="staff-shell">
      <a className="skip-link" href="#workspace-main">Bỏ qua điều hướng</a>
      <aside className="staff-sidebar">
        <div className="staff-brand">
          <img className="brand-logo" alt="HUIT CMS" src={collapsed ? compactLogo : logo} />
        </div>
        <StaffNavigation role={role} />
        <span className="sidebar-caption">HUIT CMS</span>
      </aside>

      {mobileOpen && (
        <>
          <button className="staff-backdrop" aria-label="Đóng lớp phủ điều hướng" onClick={() => setMobileOpen(false)} type="button" />
          <aside className="staff-mobile-sidebar">
            <div className="staff-brand">
              <img className="brand-logo" alt="HUIT CMS" src={logo} />
              <button className="icon-button" aria-label="Đóng menu điều hướng" onClick={() => setMobileOpen(false)} type="button">
                <MenuFoldOutlined />
              </button>
            </div>
            <StaffNavigation mobile onNavigate={() => setMobileOpen(false)} role={role} />
          </aside>
        </>
      )}

      <div className="staff-workspace">
        <header className="staff-header">
          <div className="staff-header-leading">
            <button className="icon-button mobile-menu-button" aria-label="Mở menu điều hướng" onClick={() => setMobileOpen(true)} type="button">
              <MenuUnfoldOutlined />
            </button>
            <button
              className="icon-button desktop-collapse-button"
              aria-label={collapsed ? "Mở rộng thanh điều hướng" : "Thu gọn thanh điều hướng"}
              onClick={() => setCollapsed((current) => !current)}
              type="button"
            >
              {collapsed ? <MenuUnfoldOutlined /> : <MenuFoldOutlined />}
            </button>
          </div>
          <div className="staff-header-actions">
            <div className="staff-user">
              <strong>{role === "admin" ? "Quản trị viên" : "Giảng viên"}</strong>
              <span>{roleLabel}</span>
            </div>
            <Button icon={<LogoutOutlined />} onClick={() => void logout()}>Đăng xuất</Button>
          </div>
        </header>
        <main id="workspace-main" className="workspace-content">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
