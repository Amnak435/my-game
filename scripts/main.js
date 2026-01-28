const title = document.querySelector('.title')
const leaf1 = document.querySelector('.leaf1')
const leaf2 = document.querySelector('.leaf2')
const bush2 = document.querySelector('.bush2')
const mount1 = document.querySelector('.mount1')
const mount2 = document.querySelector('.mount2')

document.addEventListener('scroll', function () {
    let value = window.scrollY
    title.style.marginTop = value * 1.1 + 'px'

    leaf1.style.marginLeft = -value + 'px'
    leaf2.style.marginLeft = value + 'px'

    bush2.style.marginBottom = -value + 'px'

    mount1.style.marginBottom = -value * 1.1 + 'px'
    mount2.style.marginBottom = -value * 1.2 + 'px'
})

const shareBtn = document.getElementById('shareButton');
if (shareBtn) {
    shareBtn.addEventListener('click', () => {
        const shareData = {
            title: 'Main Father and Son Game',
            text: 'Checkout this awesome game featuring Ismaeel and Usman!',
            url: window.location.href
        };
        if (navigator.share) {
            navigator.share(shareData).catch(err => console.log('Error sharing', err));
        } else {
            navigator.clipboard.writeText(window.location.href);
            alert('Game link copied to clipboard!');
        }
    });
}