REMOTE_ROOT = '/* @echo DOC_ROOT */'
STOREFRONT = '/* @echo STOREFRONT */'
ACCOUNT_NAME = '/* @echo ACCOUNT_NAME */'
#load from config if on production build

parentURL ='';
if(parent != window)
  parentURL = document.referrer
currentDomain = parentURL.replace('http:', '').replace('https:', '').replace(/\/itm\/.*/, '')
toValidUrl = (sce, url) ->
  sce.trustAsResourceUrl(REMOTE_ROOT+url)

angular.module("descPage", [])
.controller "descPageCtrl", ["$scope", ($scope)->
  $scope.activeDescSubPage = "description"
  $scope.familyImage = __listingData.imageDir + __listingData.itemFamily + ".jpg"
  $scope.setActiveDescSubPage = (desc) ->
    $scope.activeDescSubPage = desc
  $scope.storeURL = currentDomain.replace('www', 'stores') + "/"+ STOREFRONT
  $scope.subscribeURL = currentDomain.replace('www', 'my') + '/ws/eBayISAPI.dll?AcceptSavedSeller&sellerid=' + ACCOUNT_NAME
  $scope.followURL = currentDomain + '/usr/' + ACCOUNT_NAME
  if ebayItemID?
    $scope.watchURL = currentDomain + '/myb/WatchListAdd?SubmitAction.AddToListVI=x&item=' + ebayItemID
    $scope.addToCartURL = currentDomain.replace('www', 'cart.payments') + '/sc/add?item=iid:'+ebayItemID+',qty:1&ssPageName=CART:ATC'
    $scope.buyNowURL = currentDomain.replace('www', 'checkout.payments') + '/ws/eBayISAPI.dll?XOProcessor&TransactionId=-1&xoversion=ds3&pum=pudo&item='+ebayItemID+'&pt=LH_DefaultDomain_3'


]
.directive "hoverSrc", ->
  return {
    restrict: 'A'
    link: (scope, elem, attrs) ->
      origSrc = attrs.src
      elem.on("mouseenter", -> elem.attr("src", attrs.hoverSrc))
      elem.on("mouseleave", -> elem.attr("src", origSrc))
      #preload hover image in advance
      a = new Image()
      a.src=attrs.hoverSrc
  }
.directive "zoomable", ["$timeout","$interval", "$sce", ($timeout, $interval, $sce)->
  return {
  restrict: 'A'
  link: (scope, elem, attrs) ->
    elem.find("img").on("load", ->
      a = new Image()
      a.src=this.src
      a.onload = ->
        if this.width > 500
          elem.find(".zoomImg").remove()
          elem.zoom()
        else
          elem.trigger('zoom.destroy')
    )
  }
]
.directive "headerTemplate", ["$interval", "$sce", ($interval, $sce)->
  return {
  templateUrl: toValidUrl($sce, "res/partials/header.html"),
  replace: true
  link: (scope) ->
    #rotate banners
    scope.bannerIndex = 0
    $interval(->
      scope.bannerIndex +=1
      scope.bannerIndex = scope.bannerIndex % 4
    ,5000
    )
    $("#scrollable-logo-container").mThumbnailScroller(
      {
        axis:"x",
        type:"click-thumb",
        markup:{
          buttonsPlaceholder: "#logo-scroller-buttons",
          buttonsHTML: {
            up:"&uarr;",
            down:"<img src='...' />",
            left:"<div class=\"sprite1-logo sprite1-arrow-left-logo\"></div>",
            right:"<div class=\"sprite1-logo sprite1-arrow-right-logo\"></div>"
          }
        }
      }
    )
  }
]
.directive "otherProductsArea", ["$interval", "$sce", ($interval, $sce)->
    return {
      templateUrl: toValidUrl($sce, "res/partials/other-products-area.html"),
      replace: true
      link: (scope) ->        
        $("#scrollable-products-container").mThumbnailScroller(
          {
                axis:"x",
                type:"click-thumb",
                markup:{
                    buttonsPlaceholder: "#products-scroller-buttons",
                    buttonsHTML: {
                        up:"&uarr;",
                        down:"<img src='...' />",
                        left:"<div class=\"sprite1 sprite1-arrow-left\"></div>",
                        right:"<div class=\"sprite1 sprite1-arrow-right\"></div>"
                  }
              }
          }
        )
    }
]
.directive "productImageArea", ["$interval", "$sce", ($interval, $sce)->
  return {
  templateUrl: toValidUrl($sce, "res/partials/product-image-area.html"),
  replace: true
  link: (scope) ->
  
    scope.designImage = __listingData["designImage"]
    scope.designName = __listingData["designName"]
    scope.featureImage = __listingData["featureImage"]
    scope.featureName = __listingData["featureName"]
    scope.familyImage = __listingData["familyImage"]
    
    scope.activeImageType = 'design'

    scope.setActiveImage = (type) ->
        scope.activeImageType = type
        if type == 'feature'
            scope.activeImage = scope.featureImage
            scope.activeImageTitle = scope.featureName
        else
            scope.activeImage = scope.designImage
            scope.activeImageTitle = scope.designName
            
    scope.setActiveImage('design')
  }
]
.directive "leftSidebar", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/left-sidebar.html"), replace: true}
]
.directive "mainContentTemplate", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/main-content.html"), replace: true}
]
.directive "footerContainer",  ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/footer-container.html"), replace: true}
]
.directive "newestTemplate", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/newest.html"), replace: true}
]
.directive "bottomContentTemplate", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/bottom-content.html"), replace: true}
]
.directive "supportSubPage", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/support-sub-page.html"), replace: true}
]
.directive "companySubPage", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/company-sub-page.html"), replace: true}
]
.directive "copyrightSubPage", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/copyright-sub-page.html"), replace: true}
]
.directive "descHeaderTabs", ["$sce", ($sce) ->
  return {templateUrl: toValidUrl($sce, "res/partials/desc-header-tabs.html"), replace: true}
]
.directive "brands", ["$interval", "$sce", ($interval, $sce)->
  return {
  templateUrl: toValidUrl($sce, "../../constantimages/brands.html"),
  replace: true
  link: (scope) ->
    $("#scrollable-logo-container").mThumbnailScroller(
      {
        axis:"x",
        type:"click-thumb",
        markup:{
          buttonsPlaceholder: "#logo-scroller-buttons",
          buttonsHTML: {
            up:"&uarr;",
            down:"<img src='...' />",
            left:"<div class=\"sprite1-logo sprite1-arrow-left-logo\"></div>",
            right:"<div class=\"sprite1-logo sprite1-arrow-right-logo\"></div>"
          }
        }
      }
    )
  }
]