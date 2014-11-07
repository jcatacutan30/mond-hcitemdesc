angular.module("descPage", [])
.controller "descPageCtrl", ["$scope", ($scope)->
  $scope.test = "Hello World!"
  $scope.activeDescSubPage = "description"
  $scope.setActiveDescSubPage = (desc) ->
    $scope.activeDescSubPage = desc
]
.directive "hoverSrc", ->
  return {
    restrict: 'A'
    link: (scope, elem, attrs) ->
      origSrc = attrs.src
      elem.on("mouseenter", -> elem.attr("src", attrs.hoverSrc))
      elem.on("mouseleave", -> elem.attr("src", origSrc))
  }
.directive "zoomable", ["$timeout","$interval", ($timeout, $interval)->
    return {
    restrict: 'A'
    link: (scope, elem, attrs) ->
      console.log(elem)
      elem.find("img").on("load", ->
        console.log(this.width)
        a = new Image()
        a.src=this.src
        a.onload = ->
          if this.width > 500
            elem.find(".zoomImg").remove()
            elem.zoom()
      )
    }
  ]
.directive "headerTemplate", ["$interval",  ($interval)->
    return {
    templateUrl: "res/partials/header.html",
    replace: true
    link: (scope) ->
      #rotate banners
      scope.bannerIndex = 0
      $interval(->
        scope.bannerIndex +=1
        scope.bannerIndex = scope.bannerIndex % 4
      ,5000
      )
    }
  ]
.directive "productImageArea", ["$interval",  ($interval)->
  return {
  templateUrl: "res/partials/product-image-area.html",
  replace: true
  link: (scope) ->
    scope.images = []
    image_count = thumbnails
    for i in [1..image_count] by 1
      console.log(i)
      scope.images.push(imageDir+itemName+"-"+i+".jpg")
    scope.activeImage=scope.images[0]
    scope.setActiveImage = (img) ->
      scope.activeImage = img
  }
]
.directive "leftSidebar", ->
  return {templateUrl: "res/partials/left-sidebar.html", replace: true}
.directive "mainContentTemplate", ->
  return {templateUrl: "res/partials/main-content.html", replace: true}
.directive "footerContainer", ->
  return {templateUrl: "res/partials/footer-container.html", replace: true}
.directive "shopTemplate", ->
  return {templateUrl: "res/partials/shop.html", replace: true}
.directive "topsellersTemplate", ->
  return {templateUrl: "res/partials/topsellers.html", replace: true}
.directive "newestTemplate", ->
  return {templateUrl: "res/partials/newest.html", replace: true}
.directive "bottomContentTemplate", ->
  return {templateUrl: "res/partials/bottom-content.html", replace: true}
