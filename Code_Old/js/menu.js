const response = await fetch("http://localhost:4000/user/login", {
      method: "POST",
      body: formData,
    });
  
dayjs.extend(window.dayjs_plugin_relativeTime);
dayjs.locale("vi");
const elMenu = document.getElementById("mainMenu");

//RENDER MENUS

API.get(`/categories_news`).then((response) => {


    const token = localStorage.getItem(ACCESS_TOKEN);

    API.get('/auth/me', {
        headers: {
            Authorization: `Bearer ${token}`,
        },
    })
    .then((resMe) => {
      
        const name = resMe.data.data.name;
        
        elMenu.innerHTML += `
        <li class="menu-item echo-has-dropdown" >
        <a href="#" class="echo-dropdown-main-element">${name}</a>
        <ul class="echo-submenu list-unstyled menu-pages">
          <li><a href="profile.html">Thông tin tài khoản</a></li>
          <li><a href="change-password.html">Thay đổi mật khẩu</a></li>
          <li><a href="#" id="btnLogout">Đăng xuất</a></li>
        </ul>
      </li>`
    })
    .catch((err) => {
      elMenu.innerHTML += `
        <li class="menu-item echo-has-dropdown" >
        <a href="#" class="echo-dropdown-main-element">Tài khoản</a>
        <ul class="echo-submenu list-unstyled menu-pages">
          <li><a href="login.html">Đăng nhập</a></li>
          <li><a href="register.html">Đăng ký</a></li>
        </ul>
      </li>`;
    });
});


elMenu.addEventListener('click', function (e) {
  

  const el = e.target;

  if (el.id === 'btnLogout') {
    e.preventDefault();
    localStorage.removeItem(ACCESS_TOKEN);
    window.location.href = 'index.html';
  }
});
  