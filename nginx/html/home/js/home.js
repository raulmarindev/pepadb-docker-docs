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


//Arrow back to top and Enhanced UX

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
    $('html, body').animate({ scrollTop: 0 }, 300);
  });

  // Page load animation
  $(window).on('load', function () {
    $('body').addClass('loaded');
    $('.page-transition').addClass('loaded');
  });

  // Intersection Observer for scroll animations
  const observerOptions = {
    threshold: 0.1,
    rootMargin: '0px 0px -50px 0px'
  };

  const observer = new IntersectionObserver(function (entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.add('animate');
      }
    });
  }, observerOptions);

  // Observe elements for scroll animation
  $('.animate-on-scroll').each(function () {
    observer.observe(this);
  });

  // Enhanced number counting animation
  function animateNumbers() {
    $('.numbers-digit').each(function () {
      const $this = $(this);
      const target = parseInt($this.text());
      $this.text('0');

      $({ count: 0 }).animate({ count: target }, {
        duration: 2000,
        easing: 'swing',
        step: function () {
          $this.text(Math.floor(this.count).toLocaleString());
        },
        complete: function () {
          $this.text(target.toLocaleString());
        }
      });
    });
  }

  // Trigger number animation when numbers section is visible
  const numbersObserver = new IntersectionObserver(function (entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        animateNumbers();
        numbersObserver.unobserve(entry.target);
      }
    });
  }, { threshold: 0.5 });

  if ($('.numbers-area').length) {
    numbersObserver.observe($('.numbers-area')[0]);
  }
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












