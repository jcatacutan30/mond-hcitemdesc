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
.directive "mainContentTemplate", ->
  return {templateUrl: "res/partials/main-content.html", replace: true}

.directive "hottestTemplate", ->
  return {templateUrl: "res/partials/hottest.html", replace: true}
.directive "shopTemplate", ->
  return {templateUrl: "res/partials/shop.html", replace: true}
.directive "topsellersTemplate", ->
  return {templateUrl: "res/partials/topsellers.html", replace: true}
.directive "newestTemplate", ->
  return {templateUrl: "res/partials/newest.html", replace: true}
.directive "bottomContentTemplate", ->
  return {templateUrl: "res/partials/bottom-content.html", replace: true}
