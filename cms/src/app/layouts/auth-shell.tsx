import type { CSSProperties } from "react";
import { Outlet } from "react-router-dom";
import loginBackground from "../../../assets/images/cms-login-school-background.jpg";
import logo from "../../../assets/images/long_logo.png";

export function AuthShell() {
  const shellStyle = {
    "--auth-background": `url(${loginBackground})`,
  } as CSSProperties;

  return (
    <main className="auth-shell" data-testid="source-login-background" style={shellStyle}>
      <section className="auth-source-card" data-testid="source-login-card">
        <aside className="auth-visual-panel" aria-label="Giới thiệu CMS HUIT">
          <span className="auth-visual-badge">HUIT STAFF CMS</span>
          <h1>Cổng CMS HUIT</h1>
          <p>Quản lý môn học, đề tài, nhóm sinh viên cho Giảng viên; Quản lý tài khoản, chương trình dạy cho Quản trị viên</p>
          <ul className="auth-visual-list" aria-label="Tính năng chính">
            <li>Quản trị viên</li>
            <li>Giảng viên</li>
            <li>Báo cáo học vụ</li>
          </ul>
        </aside>
        <section className="auth-panel">
          <div className="auth-brand">
            <img className="brand-logo" alt="HUIT CMS" src={logo} />
          </div>
          <Outlet />
        </section>
      </section>
    </main>
  );
}
