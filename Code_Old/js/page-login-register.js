const listImage = document.querySelector(".list-image");
const imgs = document.getElementsByTagName("img");
const length = imgs.length;
let current = 0;
setInterval(() => {
  if (current == length - 1) {
    current--;
    let width = imgs[0].offsetWidth;
   
    listImage.style.transform = `translateX(${width * 1 * current}px)`;
  } else {
    current++;
    let width = imgs[0].offsetWidth;
    listImage.style.transform = `translateX(${width * -1 * current}px)`;
  }
}, 3000);

