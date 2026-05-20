const elbtnlogout = document.getElementById("btnLog");


// const ACCESS_TOKEN = 'ACCESS_TOKEN';
const token = localStorage.getItem("token");
elbtnlogout.addEventListener('click', function (e) {
  

    const el = e.target;
  
    if (el.id === 'btnLog') {
      e.preventDefault();

      localStorage.clear();
      localStorage.removeItem(token);
      window.location.href = 'page-login-register.html';
    }
});
    