//APP-DATA-MODAL
$(document).ready(function () {
  $('body').on('click', '#btn-color-targets > .btn', function () {
    var color = $(this).data('target-color');
    $('#modalColor').attr('data-modal-color', color);
  });
});

//METADATA

var $cardContainer = $('.download-cards');
var $downloadCard = $('.download-card__content');
var $imageBox = $('.download-card__image');
var $viewTrigger = $('button-meta').attr('data', 'trigger');

function loadImages() {
  $imageBox.each(function () {
    var url = $(this).attr('data-image');
    $(this)
      .css('background-image', 'url(' + url + ')')
      .removeAttr('data-image');
  });
}

function swapTriggerActiveClass(e) {
  $viewTrigger.removeClass('active');
  $(e.target).addClass('active');
}

function swapView(e) {
  var $currentView = $(e.target).attr('data-trigger');
  $cardContainer.attr('data-view', $currentView);
}

$(document).ready(function () {
  loadImages();
  $viewTrigger.click(function (e) {
    swapTriggerActiveClass(e);
    swapView(e);
  });
});


//Arrow back to top

$(document).ready(function () {
  // Show or hide the sticky footer button
  $(window).scroll(function () {
    if ($(this).scrollTop() > 200) {
      $('.go-top').fadeIn(200);
    } else {
      $('.go-top').fadeOut(200);
    }
  });

  // Animate the scroll to top
  $('.go-top').click(function (event) {
    event.preventDefault();

    $('html, body').animate({ scrollTop: 0 }, 200);
  });
});

//Clipboard js

new ClipboardJS('.btn');

// Carousel media

// Twitter embed optimization
function loadTwitterWidgets() {
  const script = document.createElement('script');
  script.src = "https://platform.twitter.com/widgets.js";
  script.async = true;
  script.defer = true;
  document.body.appendChild(script);
}

// Load Twitter widgets when user scrolls near the tweets section
const tweetSection = document.getElementById('row-tweet');
const observer = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      loadTwitterWidgets();
      observer.disconnect();
    }
  });
}, {
  rootMargin: '150px 0px' // Load when within 150px of viewport
});

if (tweetSection) {
  observer.observe(tweetSection);
}












