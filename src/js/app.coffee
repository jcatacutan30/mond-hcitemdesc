REMOTE_ROOT = '/* @echo DOC_ROOT */'
STOREFRONT = '/* @echo STOREFRONT */'
ACCOUNT_NAME = '/* @echo ACCOUNT_NAME */'
FEATURE_IMAGE_PATH = '/* @echo FEATURE_IMAGE_PATH */'
FEATURE_IMAGE_COUNT = '/* @echo FEATURE_IMAGE_COUNT */'

#load from config if on production build

parentURL ='';
if(parent != window)
  parentURL = document.referrer
currentDomain = parentURL.replace('http:', '').replace('https:', '').replace(/\/itm\/\d+/, '')
toValidUrl = (sce, url) ->
  sce.trustAsResourceUrl(REMOTE_ROOT+url)

angular.module("descPage", [])
.controller "descPageCtrl", ["$scope", ($scope)->
  $scope.activeDescSubPage = "description"
  $scope.familyImage = __listingData.imageDir + __listingData.itemFamily + ".jpg"
  $scope.setActiveDescSubPage = (desc) ->
    $scope.activeDescSubPage = desc
  $scope.storeURL = currentDomain.replace('www', 'stores') + "/"+ STOREFRONT
  console.log($scope.storeURL)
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
  }
]
.directive "otherProductsArea", ["$interval", "$sce", ($interval, $sce)->
    return {
      templateUrl: toValidUrl($sce, "res/partials/other-products-area.html"),
      replace: true
      link: (scope) ->
<<<<<<< HEAD
      
        scope.listingType =__listingData["type"]
        scope.images = []
        
        if scope.listingType == "single"
          image_count = __listingData.thumbnailsCount
          for i in [1..image_count] by 1
            scope.images.push(__listingData.imageDir+__listingData.itemName+"-"+i+".jpg")
          
        else if  (scope.listingType == "variation" or scope.listingType == "multiple")
          for image in __listingData.imageNames
            scope.images.push(__listingData.imageDir+image.design+"-"+__listingData.imageNameSuffix+".jpg")

        $("#scroller-thumbnails-1").mThumbnailScroller({
            axis:"y",
            type:"click-thumb",
            markup:{
                buttonsPlaceholder: "#feature-scroller-arrows",
                buttonsHTML: {
                    up:"<div class=\"thumb-scroll-up sprite1 sprite1-arrow-up\"></div>",
                    down:"<div class=\"thumb-scroll-down\ sprite1 sprite1-arrow-down\"></div>",
                }
            }
        })

        
        if ((scope.listingType == "multiple" || scope.listingType == "variation") && scope.images.length > 3)
            console.log('in')
            $("#scroller-thumbnails-2").mThumbnailScroller({
                axis:"y",
                type:"click-thumb",
                markup:{
                    buttonsPlaceholder: "#design-scroller-arrows",
                    buttonsHTML: {
                        up:"<div class=\"thumb-scroll-up sprite1 sprite1-arrow-up\"></div>",
                        down:"<div class=\"thumb-scroll-down\ sprite1 sprite1-arrow-down\"></div>",
                    }
                }
            })
=======
  
        scope.listingType =__listingData["type"]
    
        $("#scroller-thumbnails-1").mThumbnailScroller(
          {
                axis:"y",
                type:"click-thumb",
                markup:{
                    buttonsPlaceholder: "#feature-scroller-arrows",
                    buttonsHTML: {
                        up:"<div class=\"thumb-scroll-up sprite1 sprite1-arrow-up\"></div>",
                        down:"<div class=\"thumb-scroll-down\ sprite1 sprite1-arrow-down\"></div>",
                  }
              }
          }
        )
  
        if scope.listingType == "multiple" || scope.listingType == "variation"
            $("#scroller-thumbnails-2").mThumbnailScroller(
              {
                    axis:"y",
                    type:"click-thumb",
                    markup:{
                        buttonsPlaceholder: "#design-scroller-arrows",
                        buttonsHTML: {
                            up:"<div class=\"thumb-scroll-up sprite1 sprite1-arrow-up\"></div>",
                            down:"<div class=\"thumb-scroll-down\ sprite1 sprite1-arrow-down\"></div>",
                      }
                  }
              }
            )
>>>>>>> b9b2c626545a630675a72fb71cdf82871500c7c9
        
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
  
    scope.images = []
    scope.featureimages = []
    scope.listingType =__listingData["type"]
<<<<<<< HEAD
    
=======
>>>>>>> b9b2c626545a630675a72fb71cdf82871500c7c9
    scope.brand = __listingData["brand"]
    scope.language = __listingData["language"]
    scope.productUnit = __listingData["featureProductColorUnit"]
    
    scope.featureimages.push(FEATURE_IMAGE_PATH + scope.brand + '/' + scope.language + '/' + scope.productUnit + '-1.jpg')
    scope.featureimages.push(FEATURE_IMAGE_PATH + scope.brand + '/' + scope.language + '/' + scope.productUnit + '-2.jpg')
    scope.featureimages.push(FEATURE_IMAGE_PATH + scope.brand + '/' + scope.language + '/' + scope.productUnit + '-3.jpg')
    scope.featureimages.push(FEATURE_IMAGE_PATH + scope.brand + '/' + scope.language + '/' + scope.productUnit + '-4.jpg')
<<<<<<< HEAD

=======
>>>>>>> b9b2c626545a630675a72fb71cdf82871500c7c9
    
    scope.setActiveImage = (index=0) ->
      scope.activeFeatureIndex = -1
      scope.activeIndex = index
      scope.activeImage = scope.images[index]
      if  (scope.listingType == "variation" or scope.listingType == "multiple")
        scope.activeImageTitle = __listingData.imageNames[index].name
        
    scope.setActiveFeatureImage = (index=0) ->
      scope.activeFeatureIndex = index
      scope.activeIndex = -1
      scope.activeImage = scope.featureimages[index]
      if  (scope.listingType == "variation" or scope.listingType == "multiple")
        scope.activeImageTitle = '  '

    if scope.listingType == "single"
      image_count = __listingData.thumbnailsCount
      for i in [1..image_count] by 1
<<<<<<< HEAD
        console.log(i)
=======
>>>>>>> b9b2c626545a630675a72fb71cdf82871500c7c9
        scope.images.push(__listingData.imageDir+__listingData.itemName+"-"+i+".jpg")
      scope.activeImage=scope.images[0]
      
    else if  (scope.listingType == "variation" or scope.listingType == "multiple")
      for image in __listingData.imageNames
        scope.images.push(__listingData.imageDir+image.design+"-"+__listingData.imageNameSuffix+".jpg")
        
    scope.setActiveImage(0)
      
    scope.thumbnailDown = (e, units)->
      e.preventDefault()
      scrollable = $('#thumbnails .scrollable')
      initScroll = scrollable.scrollTop()
      scrollable.scrollTop(initScroll + units)
      return true
      
    scope.thumbnailsUp = (e, units)->
      e.preventDefault()
      scrollable = $('#thumbnails .scrollable')
      initScroll = scrollable.scrollTop()
      scrollable.scrollTop(initScroll - units)
      return true
<<<<<<< HEAD
=======

>>>>>>> b9b2c626545a630675a72fb71cdf82871500c7c9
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