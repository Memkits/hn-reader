
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |respo-markdown.calcit/ |reel.calcit/ |alerts.calcit/ |respo-feather.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-comment-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-comment-list (coord resource highlighted)
            let
                highlighted-id $ first highlighted
                raw-highlighted-index $ last highlighted
                highlighted-index $ if (.some? raw-highlighted-index)
                  Some $ decode-map-as (.unwrap raw-highlighted-index) 'Number
                  , None
              keyed->
                {} (:class-name css/row)
                  :style $ {} $ :height |100%
                -> coord $ map-indexed $ fn (idx parent-id)
                  keyed-element parent-id $ let
                      item $ if (= 0 idx)
                        .unwrap-or
                          get (:topics resource) parent-id
                          , None
                        .unwrap-or
                          get (:replies resource) parent-id
                          , None
                      parent-label $ match parent-id
                        (Number id) (str id)
                        (String id) id
                      kids $ app.schema/read-kids item
                    div
                      {} $ :class-name $ str-spaced css/column css-comment-list
                      if (= 0 idx)
                        comp-topic-parent $ .unwrap-or
                          get (:topics resource) parent-id
                          , None
                        comp-reply-parent
                          .unwrap-or
                            get (:replies resource) parent-id
                            , None
                          fn (d!)
                            fn-type $ Fn
                              Fn app.schema/Op (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            d! $ app.schema/Op :router $ slice coord 0 (Some idx)
                      keyed->
                        {} (:class-name css/expand)
                          :style $ {} $ :padding "|40px 8px 160px 8px"
                        -> kids
                          filter $ fn (reply-id)
                            let
                                reply $ .unwrap-or
                                  get (:replies resource) reply-id
                                  , None
                              not $ reply-hidden? reply
                          map $ fn (reply-id)
                            keyed-component reply-id $ let
                                reply $ .unwrap-or
                                  get (:replies resource) reply-id
                                  , None
                                reply-label $ id->string reply-id
                                k $ str parent-label |+ reply-label
                              respo.core/memo-comp-by k comp-reply reply (includes? coord reply-id)
                                match highlighted-id
                                  (:some id)
                                    if
                                      = (id->string id) reply-label
                                      , highlighted-index None
                                  (:none) None
                                , idx
          :examples $ []
          :schema $ quote $ Fn (List app.schema/ItemId) app.schema/Resource (List app.schema/ItemId) (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel resource on-control!)
            let
                store $ :store reel
                states $ match (get store :states)
                  (:some v)
                    match v
                      (Map m) m
                      _ $ {}
                  (:none) ({})
                router $ match (get store :router)
                  (:some v)
                    match v
                      (Map m)
                        decode-map-as m $ Map Tag Dynamic
                      _ $ {}
                  (:none) ({})
                router-data $ match (get router :data)
                  (:some v)
                    decode-map-as v $ List app.schema/ItemId
                  (:none) ([])
                highlighted $ match (get store :highlighted)
                  (:some v)
                    match v
                      (Option _) ([])
                      _ $ decode-map-as v $ List app.schema/ItemId
                  (:none) ([])
                focus-id $ first router-data
              div
                {}
                  :class-name $ str-spaced css/fullscreen css/global css/row
                  :style $ {} $ :overflow-x :auto
                comp-topic-list (>> states :topics) resource focus-id
                match focus-id
                  (:some id)
                    comp-frame $ .unwrap-or
                      get (:topics resource) id
                      , None
                  (:none) (comp-frame None)
                comp-comment-list router-data resource highlighted
                div $ {} $ :style
                  {} $ :width |80vw
                div
                  {} $ :style $ {} (:padding "|16px 16px")
                  div ({}) (<> "|HN Reader on GitHub")
                  div ({})
                    a $ {}
                      :style $ {} (:font-size 12) (:text-decoration :none) (:line-height |12px) (:font-family ui/font-fancy)
                      :target |_blank
                      :inner-text |https://github.com/Memkits/hn-reader
                      :href |https://github.com/Memkits/hn-reader
                if dev?
                  Some $ comp-inspect |store store $ {} (:bottom 0)
                  , None
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :examples $ []
          :schema $ quote $ Fn
            reel.typed/State app.schema/Op $ Map Tag respo.schema/StateValue
            , app.schema/Resource
              Fn reel.typed/Control (-> Unit) (:features :io :state)
              -> respo.schema/Component
              :features :io :state
              :open :decode
        'comp-frame $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-frame (topic)
            if
              match topic
                (Map _) true
                _ false
              []
                effect-load $ match (app.schema/read-field-opt topic :url)
                  (:some v)
                    match v
                      (String s) (Some s)
                      _ None
                  (:none) None
                div
                  {} $ :class-name $ str-spaced css/column style-iframe-container
                  div
                    {} $ :class-name $ str-spaced css/row-parted style-address
                    a $ {}
                      :inner-text $ read-field topic :url
                      :href $ read-field topic :url
                      :target |_blank
                    span $ {} (:inner-text |Full) (:class-name css/link)
                      :style $ {} $ :height |16px
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                          :features :js-ffi
                        js/document.body.requestFullscreen
                        , &unit
                  create-element :iframe $ {} (:class-name css/expand)
                    :style $ {} $ :border :none
                    :id |frame
                    :innerHTML "|Not loaded."
              [] $ span $ {}
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'comp-reply $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-reply (reply selected? highlighted-idx idx)
            []
              effect-height! $ match reply
                (Map _) true
                _ false
              if
                match reply
                  (Map _) false
                  _ true
                div
                  {} $ :class-name style-reply-empty
                  <> (str "|Data from network")
                    {} $ :font-family ui/font-fancy
                let
                    has-kids $ >
                      .len $ app.schema/read-kids reply
                      , 0
                  div
                    {} $ :class-name $ str-spaced |reply css-reply (if selected? css-topic-selected |)
                    let
                        content $ read-field reply :text
                        paragraphs $ split
                          match content
                            (String s) s
                            _ |
                          , |<p>
                        audio-target $ config/get-audio-target
                      list-> ({})
                        map-indexed paragraphs $ fn (idx block)
                          [] idx $ div
                            {}
                              :style $ {} $ :position :relative
                              :class-name style-reply-paragraph
                            if (.some? audio-target)
                              Some $ div
                                {} $ :class-name $ str-spaced |clickable-container css-p-content
                                comp-icon :volume-1
                                  {} (:font-size 18) (:cursor :pointer) (:line-height 1)
                                    :color $ hsl 200 80 70
                                  fn (e d!)
                                    fn-type $ Fn respo.schema/RespoEvent
                                      Fn app.schema/Op (-> Unit) (:features :io :state)
                                      -> Unit
                                      :features :io :state
                                    match (.unwrap audio-target)
                                      |azure $ speech-via-api! (html->readable block)
                                        fn () $ d! $ app.schema/Op :highlight
                                          assert-type
                                            []
                                              decode-map-as (read-field reply :id) app.schema/ItemId
                                              , idx
                                            Tuple app.schema/ItemId Number
                                        fn $
                                      _ $ do
                                        read-text! $ html->readable block
                                        d! $ app.schema/Op :highlight $ assert-type
                                          []
                                            decode-map-as (read-field reply :id) app.schema/ItemId
                                            , idx
                                          Tuple app.schema/ItemId Number
                              , None
                            div
                              {} $ :style $ if
                                and (.some? highlighted-idx)
                                  = idx $ .unwrap highlighted-idx
                                {} (:line-height |21px) (:font-size 13)
                                  :background-color $ hsl 80 80 90
                                {} (:line-height |21px) (:font-size 13)
                              comp-md block $ {}
                    div
                      {} $ :class-name css-reply-footer
                      div
                        {} $ :class-name $ str-spaced css/row-middle css-reply-footer-meta
                        <>
                          str |@ $ app.schema/read-string reply :by
                          , css-replay-content
                        space-x 8
                        comp-time $ decode-map-as (read-field reply :time) 'Number
                        space-x 8
                        a $ {} (:inner-text |#) (:target |_blank)
                          :href $ str |https://news.ycombinator.com/item?id= (app.schema/read-string reply :id) |&noRedirect=true
                          :class-name css-external-link
                      let
                          size $ .len $ app.schema/read-kids reply
                        if (> size 0)
                          div
                            {} (:class-name css-open-replies)
                              :on-click $ fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn app.schema/Op $ -> Unit
                                  -> Unit
                                let
                                    reply-id $ decode-map-as (read-field reply :id) app.schema/ItemId
                                  d! $ app.schema/Op :router-after idx reply-id
                                  d! $ app.schema/Op :load-reply reply-id
                            <> (str size "| replies") css-has-comment
                          <> "|No replies" css-no-comment
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue Bool (Option Number) Number (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'comp-reply-parent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-reply-parent (reply on-close)
            if
              match reply
                (Map _) false
                _ true
              div ({})
                <> (str "|data required")
                  {}
                    :color $ hsl 0 0 80
                    :padding 8
              if (reply-hidden? reply)
                span $ {}
                div
                  {} $ :class-name css-reply-parent
                  div
                    {} (:class-name css/row-middle)
                      :style $ {} $ :width |100%
                    comp-icon :x
                      {} (:font-size 14)
                        :color $ hsl 200 80 80
                        :cursor :pointer
                        :line-height 1
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        on-close d!
                    space-x 6
                    div $ {}
                      :innerHTML $ read-field reply :text
                      :class-name $ str-spaced css/expand css-reply-parent-content
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} $ :line-height |20px
                    div
                      {} $ :style $ {}
                        :color $ hsl 0 0 60
                      <> $ str |@ $ app.schema/read-string reply :by
                      space-x 8
                      comp-time $ decode-map-as (read-field reply :time) 'Number
                      space-x 8
                      <> $ str "|Comments: " $ .len (app.schema/read-kids reply)
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue
            Fn
              Fn app.schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
            :features :io :state
            :open :decode
        'comp-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-time (time)
            let
                snapshot $ date-snapshot $ js-ffi.shared/date-from-ms (* 1000 time)
                iso $ :iso snapshot
                current-iso $ :iso $ date-now-snapshot
              if
                = (&str:slice current-iso 0 4) (&str:slice iso 0 4)
                <> $ &str:replace (&str:slice iso 5 16) |T |
                <> $ &str:replace (&str:slice iso 0 16) |T |
          :examples $ []
          :schema $ quote $ Fn Number (-> respo.schema/Component) (:features :js-ffi)
        'comp-topic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-topic (topic style on-click)
            if
              match topic
                (Map _) false
                _ true
              div ({})
                <> "|Data from network" $ {}
                  :color $ hsl 0 0 80
                  :padding 8
                  :font-family ui/font-fancy
              div
                {}
                  :class-name $ str-spaced |hoverable css-topic
                  :style style
                  :on-click on-click
                div
                  {} $ :class-name css-topic-title
                  <>
                    str $ decode-map-as (read-field topic :score) 'Number
                    , css-topic-score
                  space-x 8
                  <> $ decode-map-as (read-field topic :title) 'String
                div
                  {} $ :class-name css-topic-desc
                  a $ {} $ :inner-text
                    str |@ $ app.schema/read-string topic :by
                  space-x 12
                  <> $ str "|Comments: " $ .len (app.schema/read-kids topic)
                  space-x 12
                  let
                      url-opt $ match (app.schema/read-field-opt topic :url)
                        (:some v)
                          match v
                            (String s) (Some s)
                            _ None
                        (:none) None
                    a $ {}
                      :inner-text $ match url-opt
                        (:some s) (get-url-host s)
                        (:none) |nothing
                      :href $ match url-opt
                        (:some s) s
                        (:none) |
                      :target |_blank
                      :style $ {} (:text-overflow :ellipsis) (:overflow :hidden)
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (Map Tag respo.schema/CssValue)
            Fn respo.schema/RespoEvent
              Fn app.schema/Op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            -> respo.schema/Component
            :features :js-ffi
            :open :decode
        'comp-topic-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-topic-list (states resource focus-id)
            let
                topics $ :top10 resource
                no-list? $ empty? topics
                load-plugin $ use-prompt-with (>> states :load)
                  {} (:text "|Topic id:") (:placeholder "|use number id from hacker news url")
                  fn (cursor next-state) (app.schema/Op :states cursor next-state)
              div
                {} (:class-name css/column)
                  :style $ {}
                    :width $ if no-list? 40 400
                    :height |100%
                    :white-space :nowrap
                    :overflow :auto
                div
                  {} (:class-name css/row-middle)
                    :style $ {} (:padding "|8px 4px")
                      :border-bottom $ str "|1px solid " $ hsl 0 0 90
                      :justify-content :flex-end
                  a $ {} (:inner-text |List) (:class-name css/link)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :top10
                if no-list?
                  <> (str |none.)
                    {}
                      :color $ hsl 0 0 80
                      :padding 8
                      :font-family ui/font-fancy
                  <> |
                list->
                  {} (:class-name css/expand)
                    :style $ {} (:padding "|0px 0 100px 0") (:overflow-x :hidden) (:text-overflow :ellipsis)
                  -> topics $ map $ fn (entry)
                    let
                        topic $ :value entry
                      [] (read-field topic :id)
                        comp-topic topic
                          if
                            match focus-id
                              (:some id)
                                match
                                  try-decode-map-as (read-field topic :id) app.schema/ItemId
                                  (:ok topic-id)
                                    = (id->string topic-id) (id->string id)
                                  (:err _) false
                              (:none) false
                            {} $ :background-color :white
                            {}
                          fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            let
                                id $ decode-map-as (read-field topic :id) app.schema/ItemId
                              d! $ app.schema/Op :load-topic id
                              d! $ app.schema/Op :router $ [] id
                div
                  {} $ :class-name css/row-parted
                  span $ {}
                  a $ {} (:inner-text |Load)
                    :class-name $ str-spaced css/link css/font-fancy! style-load
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      .show load-plugin d! $ fn (text)
                        fn-type $ Fn String $ -> Unit
                        d! $ app.schema/Op :load-topic text
                        d! $ app.schema/Op :router $ [] text
                      , &unit
                .render load-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.schema/Resource (Option app.schema/ItemId) (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'comp-topic-parent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-topic-parent (topic)
            if
              match topic
                (Map _) false
                _ true
              div ({})
                <> |loading... $ {}
                  :color $ hsl 0 0 80
                  :padding 8
              div
                {} $ :class-name $ str-spaced |hoverable css-topic-parent
                div
                  {} $ :class-name css/row-parted
                  div
                    {} $ :class-name $ str-spaced css/expand css/row-parted
                    <>
                      str $ decode-map-as (read-field topic :score) 'Number
                      , css-topic-parent-title
                    space-x 8
                    <>
                      decode-map-as (read-field topic :title) 'String
                      decode-map-as
                        .merge ui/expand $ {} (:font-size 16) (:text-overflow :ellipsis) (:overflow :hidden) (:white-space :nowrap)
                        , 'respo.schema/TextStyle
                  space-x 8
                  a $ {}
                    :href $ str |https://news.ycombinator.com/item?id= (app.schema/read-string topic :id) |&noRedirect=true
                    :inner-text |#
                    :target |_blank
                div
                  {} $ :style $ {}
                    :color $ hsl 0 0 50
                    :font-family ui/font-fancy
                    :line-height |20px
                  a $ {} $ :inner-text
                    str |@ $ app.schema/read-string topic :by
                  space-x 12
                  <> $ str "|Comments: " $ .len (app.schema/read-kids topic)
                  space-x 12
                  let
                      url-opt $ match (app.schema/read-field-opt topic :url)
                        (:some v)
                          match v
                            (String s) (Some s)
                            _ None
                        (:none) None
                    a $ {}
                      :inner-text $ match url-opt
                        (:some s) (get-url-host s)
                        (:none) |nothing
                      :href $ match url-opt
                        (:some s) s
                        (:none) |
                      :target |_blank
                      :style $ {} (:text-overflow :ellipsis) (:overflow :hidden)
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (-> respo.schema/Component) (:features :js-ffi) (:open :decode)
        'css-comment-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-comment-list
            {}
              |$0 $ {} (:width 468) (:max-width |100vw) (:height |100%) (:overflow-y :auto) (:margin-right 0) (:padding "|0 8px") (:box-sizing :border-box) (:scrollbar-width :thin)
              |&::-webkit-scrollbar $ {} $ :width |6px
              |&::-webkit-scrollbar-track $ {} $ :background-color
                hsl 0 0 100 $ Some 0
              |&::-webkit-scrollbar-thumb $ {}
                :background-color $ hsl 0 0 78
                :border-radius |999px
              |&::-webkit-scrollbar-thumb:hover $ {} $ :background-color (hsl 0 0 62)
          :examples $ []
          :schema $ quote String
        'css-external-link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-external-link
            {}
              |$0 $ {} (:font-family ui/font-fancy) (:font-size 11) (:line-height |18px)
                :color $ hsl 0 0 62
                :text-decoration :none
              |$0:hover $ {}
                :color $ hsl 0 0 46
                :text-decoration :underline
          :examples $ []
          :schema $ quote String
        'css-has-comment $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-has-comment
            {} $ |$0 $ {} (:font-family ui/font-fancy) (:font-size 11) (:line-height |18px)
          :examples $ []
          :schema $ quote String
        'css-no-comment $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-no-comment
            {} $ |$0 $ {} (:font-family ui/font-fancy) (:font-size 11) (:line-height |18px)
              :color $ hsl 0 0 80
          :examples $ []
          :schema $ quote String
        'css-open-replies $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-open-replies
            {}
              |$0 $ {} (:display :inline-block)
                :background-color $ hsl 180 26 76
                :color $ hsl 0 0 100
                :padding "|0 8px"
                :border-radius |10px
                :cursor :pointer
                :user-select :none
                :font-size 11
                :line-height |18px
                :transition-duration |300ms
              |$0:hover $ {}
                :box-shadow $ str "|0 1px 2px " $ hsl 0 0 0 (Some 0.06)
                :background-color $ hsl 190 28 72
              |$0:active $ {} $ :transform "|scale(1.02)"
          :examples $ []
          :schema $ quote String
        'css-p-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-p-content
            {} $ |$0 $ {} (:line-height 1) (:position :absolute) (:bottom 6) (:right -6)
          :examples $ []
          :schema $ quote String
        'css-replay-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-replay-content
            {} $ |$0 $ {}
              :color $ hsl 0 0 52
              :font-size 12
              :font-weight 500
              :font-family ui/font-normal
          :examples $ []
          :schema $ quote String
        'css-reply $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reply
            {}
              |$0 $ {} (:padding "|10px 18px") (:border-style :solid) (:border-width |1px) (:transition-duration |120ms)
                :transition-property |max-height,height,background-color,margin-bottom,opacity
                :transition-timing-function :linear
                :overflow :auto
                :max-height 40
                :margin-bottom 14
                :border-radius |6px
                :border-color $ hsl 0 0 88
                :background-color $ hsl 0 0 98
                :opacity 1
              |&::-webkit-scrollbar $ {} (:width |0px) (:height |0px)
              |$0:hover $ {}
                :background-color $ hsl 0 0 99
                :box-shadow $ str "|0 1px 2px " $ hsl 0 0 0 (Some 0.06)
          :examples $ []
          :schema $ quote String
        'css-reply-footer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reply-footer
            {} $ |$0 $ {} (:display :flex) (:align-items :center) (:justify-content :space-between) (:gap 8) (:margin-top 8) (:flex-wrap :wrap)
          :examples $ []
          :schema $ quote String
        'css-reply-footer-meta $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reply-footer-meta
            {} $ |$0 $ {} (:font-size 12)
              :color $ hsl 0 0 58
              :line-height |18px
              :flex-wrap :wrap
              :row-gap 2
          :examples $ []
          :schema $ quote String
        'css-reply-parent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reply-parent
            {} $ |$0 $ {} (:padding "|8px 16px")
              :border-bottom $ str "|1px solid " $ hsl 0 0 80
              :max-height 200
              :overflow :hidden
              :text-overflow :ellipsis
              :background-color $ hsl 0 0 100
          :examples $ []
          :schema $ quote String
        'css-reply-parent-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-reply-parent-content
            {} $ |$0 $ {} (:line-height |22px) (:white-space :nowrap) (:max-height 22) (:overflow :hidden) (:text-overflow :ellipsis) (:font-size 16)
          :examples $ []
          :schema $ quote String
        'css-topic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic
            {} $ |$0 $ {} (:padding "|12px 16px") (:cursor :pointer)
              :border-bottom $ str "|1px solid " $ hsl 0 0 93
          :examples $ []
          :schema $ quote String
        'css-topic-desc $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-desc
            {} $ |$0 $ {}
              :color $ hsl 0 0 50
              :font-family ui/font-fancy
              :font-size 12
              :line-height |16px
          :examples $ []
          :schema $ quote String
        'css-topic-labels $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-labels
            {} $ |$0 $ {} (:font-size 13) (:font-family ui/font-fancy)
              :color $ hsl 0 0 60
          :examples $ []
          :schema $ quote String
        'css-topic-parent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-parent
            {} $ |$0 $ {} (:padding "|8px 16px") (:cursor :pointer)
              :border-bottom $ str "|1px solid " $ hsl 0 0 80
              :cursor :default
              :background-color $ hsl 0 0 100
          :examples $ []
          :schema $ quote String
        'css-topic-parent-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-parent-title
            {} $ |$0 $ {} (:display :inline-block) (:padding "|0 6px")
              :background-color $ hsl 60 80 42
              :color :white
              :font-size 14
              :line-height |20px
              :border-radius |16px
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote String
        'css-topic-score $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-score
            {} $ |$0 $ {} (:display :inline-block) (:padding "|0 6px")
              :background-color $ hsl 60 80 42
              :color :white
              :font-size 14
              :line-height |20px
              :border-radius |16px
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote String
        'css-topic-selected $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-selected
            {} $ |$0 $ {}
              :border-color $ hsl 0 0 74
              :background-color $ hsl 0 0 99
              :box-shadow $ str "|0 1px 2px " $ hsl 0 0 0 (Some 0.07)
          :examples $ []
          :schema $ quote String
        'css-topic-title $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-topic-title
            {} $ |$0 $ {} (:font-size 14) (:text-overflow :ellipsis) (:overflow :hidden)
          :examples $ []
          :schema $ quote String
        'effect-height! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-height! (open?) (action el at?)
            if
              or (= action :mount) (= action :update)
              let
                  host-el $ element-host el
                  height $ element-scroll-height host-el
                element-set-style! host-el |maxHeight $ str (+ 16 height) |px
          :examples $ []
          :schema $ quote $ Fn Bool (-> respo.schema/Effect) (:features :js-ffi)
        'effect-load $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-load (url) (action el at-place?)
            let
                root $ element-host el
                target $ element-query-selector root |#frame
              when
                and
                  or (= action :mount) (= action :update)
                  .some? target
                let
                    frame $ .unwrap target
                  match url
                    (:some address)
                      do
                        element-set-attribute! frame |src $ str |data:, $ js/encodeURIComponent "|setting iframe..."
                        calcit.js/timeout-call 30 $ fn () $ element-set-attribute! frame |src (decode-map-as address 'String)
                    (:none)
                      element-set-attribute! frame |src $ str |data:, $ js/encodeURIComponent "|no url to display."
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Effect) (:features :js-ffi)
        'get-azure-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-azure-key ()
            match (get-env |azure-key)
              (:some key) key
              (:none)
                match (js-ffi.browser/storage-get |azure-key)
                  (:some key) key
                  (:none) (raise |Missing-Azure-speech-key)
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :io :js-ffi)
        'get-url-host $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-url-host (url)
            let
                host-url $ js-cast (calcit.js/new js/URL url) js-ffi.shared/UrlHost
              .-host host-url
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'html->readable $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn html->readable (html)
            -> html (&str:replace |<p> "| ") (&str:replace |</p> "| ") (&str:replace |<li> "| ") (&str:replace |</li> "| ") (&str:replace |<br> "| ") (&str:replace |<br/> "| ")
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'read-text! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-text! (text)
            println $ str text
            speech-synthesis-cancel!
            speech-synthesis-speak! text
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi)
        'reply-hidden? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reply-hidden? (reply)
            let
                content $ match (app.schema/read-field-opt reply :text)
                  (:some v)
                    match v
                      (String s) s
                      _ |
                  (:none) |
                dead? $ match (app.schema/read-field-opt reply :dead)
                  (:some v)
                    match v
                      (Bool b) b
                      (Number _) true
                      (String _) true
                      (Tag _) true
                      (List _) true
                      (Map _) true
                      _ false
                  (:none) false
                deleted? $ match (app.schema/read-field-opt reply :deleted)
                  (:some v)
                    match v
                      (Bool b) b
                      (Number _) true
                      (String _) true
                      (Tag _) true
                      (List _) true
                      (Map _) true
                      _ false
                  (:none) false
              or dead? deleted? (= content |[dead]) (= content |[flagged])
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue (-> Bool)
        'speech-via-api! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn speech-via-api! (text on-play on-next)
            (js-cast synthesizeAzureSpeech (Fn String String (Fn (-> Unit)) (Fn (-> Unit)) (-> Unit) (:features :io :js-ffi)))
              , text (get-azure-key) on-play on-next
            , &unit
          :examples $ []
          :schema $ quote $ Fn String
            Fn $ -> Unit
            Fn $ -> Unit
            -> Unit
            :features :io :js-ffi
        'style-address $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-address
            {} $ |& $ {} (:padding "|0 8px") (:overflow :hidden) (:width |100%)
              :background-color $ hsl 0 0 95
              :white-space :nowrap
              :border-bottom $ str "|1px solid " $ hsl 0 0 86
          :examples $ []
          :schema $ quote String
        'style-iframe-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-iframe-container
            {} $ |& $ {} (:width "|max(600px, 44vw)")
              :background-color $ hsl 0 0 100
              :margin-right 8
              :max-width |100vw
          :examples $ []
          :schema $ quote String
        'style-load $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-load
            {} $ |& $ {} (:opacity 0.5) (:font-size 12)
          :examples $ []
          :schema $ quote String
        'style-reply-box $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-reply-box
            {} (:padding "|8px 16px") (:border-width "|1px 1px 2px 1px") (:transition-duration |120ms)
              :transition-property |max-height,height,background-color,margin-bottom,opacity
              ; :transition-timing-function "|cubic-bezier(0.155, 0.495, 0.555, 1.230)"
              :transition-timing-function :linear
              :overflow :auto
              :max-height 40
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-reply-empty $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-reply-empty
            {}
              |& $ {} (:padding "|8px 16px") (:border-width "|1px 1px 2px 1px") (:transition-duration |120ms)
                :transition-property |max-height,height,background-color,margin-bottom,opacity
                :transition-timing-function :linear
                :overflow :auto
                :max-height 40
                :background-color $ hsl 0 0 99 $ Some 0
                :margin-bottom 0
                :opacity 0.2
              |&::-webkit-scrollbar $ {} (:width |0px) (:height |0px)
          :examples $ []
          :schema $ quote String
        'style-reply-paragraph $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-reply-paragraph
            {}
              |& $ {}
                :color $ hsl 0 0 50
                :position :relative
                :transition-delay |100ms
              |&::before $ {} (:content |'') (:width 3) (:position :absolute) (:height |100%)
                :background-color $ hsl 0 0 70
                :left -17
                :opacity 0
                :transition-duration |200ms
                :transition-delay |0ms
              |&:hover $ {}
                :color $ hsl 0 0 30
                :transition-delay |0ms
              |&:hover::before $ {} (:opacity 1) (:transition-delay |40ms)
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp defeffect create-element >> <> div list-> keyed-> keyed-element keyed-component button textarea span input section a
            respo.comp.space :refer $ space-x
            reel.comp.reel :refer $ comp-typed-reel
            respo-md.comp.md :refer $ comp-md
            app.config :refer $ dev?
            respo.comp.inspect :refer $ comp-inspect
            feather.core :refer $ comp-icon
            respo.css :refer $ defstyle
            respo-ui.css :as css
            app.config :as config
            app.schema :refer $ read-field id->string set-js-string!
            js-ffi.shared :refer $ UrlHost DateHost date-snapshot date-now-snapshot
            js-ffi.browser :refer $ DomElementHost element-query-selector element-set-attribute! element-set-style! element-style element-host element-scroll-height speech-synthesis-cancel! speech-synthesis-speak!
            |../entry/play-audio.js :refer $ synthesizeAzureSpeech
            respo-alerts.core :refer $ use-prompt-with
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'get-audio-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-audio-target ()
            match (get-env |audio-target)
              (:some configured) (Some configured)
              (:none) (js-ffi.browser/storage-get |audio-target)
          :examples $ []
          :schema $ quote $ Fn
            -> $ Option String
            :features :io :js-ffi
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/hn-reader/) (:title "|HN Reader") (:icon |http://cdn.tiye.me/logo/memkits.png) (:storage-key |hn-reader)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ js-ffi.browser :as browser
    'app.data-gather $ %{} 'FileEntry
      :defs $ {}
        '*on-resource-change $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *on-resource-change None
          :examples $ []
          :schema $ quote $ Ref
            Option $ Fn (-> Unit) (:features :io :js-ffi :state)
        '*resource $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *resource
            app.schema/Resource :top10 ([]) :topics ({}) :replies $ {}
          :examples $ []
          :schema $ quote $ Ref app.schema/Resource
        '*top-generation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *top-generation 0
          :examples $ []
          :schema $ quote $ Ref Number
        'PromiseStaticHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait PromiseStaticHost
            :all $ Fn JsObject $ -> JsObject
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'append-topic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn append-topic (resource topic)
            struct-with resource $ :top10 $ sort
              conj (:top10 resource) topic
              fn (a b)
                - (:rank a) (:rank b)
          :examples $ []
          :schema $ quote $ Fn app.schema/Resource app.schema/RankedTopic (-> app.schema/Resource)
        'assoc-resource-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn assoc-resource-in (resource bucket id value)
            match bucket
              (:topics)
                struct-with resource $ :topics $ assoc (:topics resource) id value
              (:replies)
                struct-with resource $ :replies $ assoc (:replies resource) id value
          :examples $ []
          :schema $ quote $ Fn app.schema/Resource app.schema/ResourceBucket app.schema/ItemId respo.schema/StateValue (-> app.schema/Resource)
        'data-get! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn data-get! (url)
            fn-type $ Fn String (-> respo.schema/StateValue) (:async)
            match
              calcit.js/js-await $ fetch-response url
              (:ok response)
                if (response :ok?)
                  match
                    calcit.js/js-await $ response-text response
                    (:ok text)
                      match (json:parse text)
                        (:ok jv) (app.schema/json->state-value jv)
                        (:err message)
                          raise $ str "|Invalid JSON: " message
                    (:err error) (raise "|Unable to read response body")
                  raise $ str "|HTTP status " $ response :status
              (:err error) (raise "|Network request failed")
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/StateValue) (:features :js-ffi)
        'item-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn item-url (id)
            str |https://hacker-news.firebaseio.com/v0/item/
              match id
                (Number number) (str number)
                (String text) text
              , |.json?print=pretty
          :examples $ []
          :schema $ quote $ Fn app.schema/ItemId (-> String)
        'load-reply! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-reply! (reply-id) (fn-type Async)
            let
                reply $ calcit.js/js-await $ data-get! (item-url reply-id)
                reply-ids $ app.schema/read-kids reply
                tasks $ map reply-ids $ fn (child-id) (load-reply-item! child-id)
              calcit.js/js-await $ .!all
                js-cast (js-ffi.contract/expect-function |Promise js/Promise) (quote PromiseStaticHost)
                calcit.js/to-js-data tasks
            , &unit
          :examples $ []
          :schema $ quote $ Fn app.schema/ItemId (-> Unit) (:features :io :js-ffi :state) (:async)
        'load-reply-item! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-reply-item! (child-id)
            start-fetch-item! (item-url child-id)
              fn (child-reply)
                fn-type $ Fn respo.schema/StateValue (-> Unit) (:features :io :js-ffi :state)
                swap! *resource assoc-resource-in (app.schema/ResourceBucket :replies) child-id child-reply
                notify-resource-change!
                , &unit
          :examples $ []
          :schema $ quote $ Fn app.schema/ItemId (-> js-ffi.shared/PromiseHost) (:features :io :js-ffi :state)
        'load-top-item! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-top-item! (generation top-ids rank)
            let
                topic-id $ .unwrap $ nth top-ids rank
              start-fetch-item! (item-url topic-id)
                fn (topic)
                  fn-type $ Fn respo.schema/StateValue (-> Unit) (:features :io :js-ffi :state)
                  when (= generation @*top-generation)
                    swap! *resource append-topic $ app.schema/RankedTopic :rank rank :value topic
                    swap! *resource assoc-resource-in (app.schema/ResourceBucket :topics) topic-id topic
                    notify-resource-change!
                  , &unit
          :examples $ []
          :schema $ quote $ Fn Number (List app.schema/ItemId) Number (-> js-ffi.shared/PromiseHost) (:features :io :js-ffi :state)
        'load-top10! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-top10! () (fn-type Async) (swap! *top-generation inc)
            let
                generation @*top-generation
              swap! *resource $ fn (resource)
                struct-with resource $ :top10 $ []
              notify-resource-change!
              let
                  raw $ calcit.js/js-await $ data-get! |https://hacker-news.firebaseio.com/v0/topstories.json?print=pretty
                when (= generation @*top-generation)
                  let
                      data $ decode-map-as raw $ List app.schema/ItemId
                      top-ids $ take data 30
                      tasks $ map
                        range $ .len top-ids
                        fn (rank) (load-top-item! generation top-ids rank)
                    calcit.js/js-await $ .!all
                      js-cast (js-ffi.contract/expect-function |Promise js/Promise) (quote PromiseStaticHost)
                      calcit.js/to-js-data tasks
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state) (:async)
        'load-topic! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-topic! (topic-id) (fn-type Async)
            let
                topic $ calcit.js/js-await $ data-get! (item-url topic-id)
                reply-ids $ app.schema/read-kids topic
                tasks $ map reply-ids $ fn (child-id) (load-reply-item! child-id)
              swap! *resource assoc-resource-in (app.schema/ResourceBucket :topics) topic-id topic
              notify-resource-change!
              calcit.js/js-await $ .!all
                js-cast (js-ffi.contract/expect-function |Promise js/Promise) (quote PromiseStaticHost)
                calcit.js/to-js-data tasks
            , &unit
          :examples $ []
          :schema $ quote $ Fn app.schema/ItemId (-> Unit) (:features :io :js-ffi :state) (:async)
        'notify-resource-change! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn notify-resource-change! ()
            match @*on-resource-change
              (:some listener!) (listener!)
              (:none) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-operation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-operation (op)
            match op
              (:top10) (load-top10!)
              (:load-topic id) (load-topic! id)
              (:load-reply id) (load-reply! id)
              _ $ eprintln "|Unknown op" op
            , &unit
          :examples $ []
          :schema $ quote $ Fn app.schema/Op (-> Unit) (:features :io :js-ffi :state)
        'set-resource-listener! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-resource-listener! (listener!)
            reset! *on-resource-change $ Some listener!
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :state
        'start-fetch-item! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start-fetch-item! (url on-data!)
            js-cast
              calcit.js/new js/Promise $ fn (resolve! reject!)
                fn-type $ Fn
                  Fn Unit $ -> Unit
                  Fn String $ -> Unit
                  -> Unit
                  :features :io :js-ffi :state
                let
                    fetch-fn $ js-cast (js-ffi.contract/expect-function |fetch js/fetch)
                      Fn String (-> JsObject) (:features :js-ffi)
                    p $ js-cast
                      js-ffi.contract/expect-object |fetch.promise $ fetch-fn url
                      quote js-ffi.shared/PromiseHost
                    p2 $ p .then! $ fn (raw-resp)
                      fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
                      let
                          resp $ js-ffi.shared/response-host raw-resp
                        if (resp :ok?)
                          let
                              tp $ js-cast
                                js-ffi.contract/expect-object |response.text $ resp .text
                                quote js-ffi.shared/PromiseHost
                              tp2 $ tp .then! $ fn (raw-text)
                                fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
                                let
                                    text $ js-ffi.contract/expect-string |fetch.text raw-text
                                  match (json:parse text)
                                    (:ok jv)
                                      do
                                        on-data! $ app.schema/json->state-value jv
                                        resolve! &unit
                                    (:err msg) (reject! msg)
                                , &unit
                            tp2 .catch! $ fn (err)
                              fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
                              reject! "|Unable to read response body"
                              , &unit
                            , &unit
                          reject! $ str "|HTTP status " $ resp :status
                      , &unit
                  p2 .catch! $ fn (err)
                    fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :state)
                    reject! "|Network request failed"
                    , &unit
                  , &unit
              quote js-ffi.shared/PromiseHost
          :examples $ []
          :schema $ quote $ Fn String
            Fn respo.schema/StateValue (-> Unit) (:features :io :js-ffi :state)
            -> js-ffi.shared/PromiseHost
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.data-gather
          :require
            |@calcit/std :refer $ promise-for promise-all
            app.schema :refer $ read-field
            js-ffi.shared :refer $ fetch-response response-text
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref
            typed/State schema/Op $ Map Tag respo.schema/StateValue
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            if (enum? op)
              match (typed/decode-control op)
                (:some control)
                  do
                    reset! *reel $ typed/apply-control updater @*reel control
                    render-app!
                (:none)
                  match op
                    (:states cursor data)
                      dispatch-op! $ schema/Op :states
                        decode-map-as cursor $ List respo.schema/CoordKey
                        respo.schema/state-value data
                    (:content c)
                      dispatch-op! $ schema/Op :content $ respo.schema/state-value c
                    (:router coord)
                      dispatch-op! $ schema/Op :router $ decode-map-as coord (List app.schema/ItemId)
                    (:router-after idx reply-id)
                      dispatch-op! $ schema/Op :router-after (decode-map-as idx Number) (decode-map-as reply-id app.schema/ItemId)
                    (:hydrate-storage d)
                      let
                          raw-map $ decode-map-as d $ Map Tag Dynamic
                          typed-map $ foldl
                            .to-list $ keys raw-map
                            assert-type ({}) (Map Tag respo.schema/StateValue)
                            fn (acc k)
                              assoc acc k $ respo.schema/state-value $ .unwrap (&map:get raw-map k)
                        dispatch-op! $ schema/Op :hydrate-storage typed-map
                    (:highlight pair)
                      dispatch-op! $ schema/Op :highlight $ decode-map-as pair (Tuple app.schema/ItemId Number)
                    (:top10)
                      dispatch-op! $ schema/Op :top10
                    (:load-topic id)
                      dispatch-op! $ schema/Op :load-topic $ decode-map-as id app.schema/ItemId
                    (:load-reply id)
                      dispatch-op! $ schema/Op :load-reply $ decode-map-as id app.schema/ItemId
                    _ $ eprintln "|Unknown op" op
              raise |Expected-Enum-operation
            , &unit
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> Unit) (:features :io :js-ffi :state) (:open :decode)
        'dispatch-op! $ %{} 'CodeEntry
          :doc "|Handle a named app operation. Network operations run outside Reel history."
          :code $ quote $ defn dispatch-op! (op)
            when config/dev? $ println |Dispatch: op
            match op
              (:top10) (on-operation op)
              (:load-topic _) (on-operation op)
              (:load-reply _) (on-operation op)
              _ $ do
                reset! *reel $ typed/record-op updater @*reel op (generate-id!) (js-ffi.shared/now-ms)
                render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'get-mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-mount-target ()
            .unwrap $ respo.ffi.browser/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            println "|Running mode:" $ if config/dev? |dev |release
            app.data-gather/set-resource-listener! render-app!
            render-app!
            listen-devtools! |k on-control!
            dispatch-op! $ schema/Op :top10
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! (e)
            js-ffi.browser/storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!) (app.data-gather/set-resource-listener! render-app!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit) (:features :io :js-ffi)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit) (:features :io :js-ffi)))
                , |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            respo.core/render-with! (get-mount-target)
              fn () $ comp-container @*reel @*resource on-control!
              , dispatch!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools!
            reel.typed :as typed
            cljs.reader :refer $ read-string
            app.config :as config
            app.data-gather :refer $ *resource on-operation
            clojure.string :as string
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            respo.ffi.browser :as respo-browser
            js-ffi.browser :as browser
            js-ffi.shared :as host
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ItemId $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ItemId Number String
          :examples $ []
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch operations of the reader, bound to the :dispatch-op type slot. HN payloads stay open data."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) respo.schema/StateValue
            :content respo.schema/StateValue
            :router $ List app.schema/ItemId
            :router-after Number app.schema/ItemId
            :hydrate-storage $ Map Tag respo.schema/StateValue
            :highlight $ Tuple app.schema/ItemId Number
            :top10
            :load-topic app.schema/ItemId
            :load-reply app.schema/ItemId
          :examples $ []
          :schema $ quote EnumDef
        'RankedTopic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RankedTopic (:rank Number) (:value respo.schema/StateValue)
          :examples $ []
          :schema $ quote StructDef
        'Resource $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Resource
            :top10 $ List app.schema/RankedTopic
            :topics $ Map app.schema/ItemId respo.schema/StateValue
            :replies $ Map app.schema/ItemId respo.schema/StateValue
          :examples $ []
          :schema $ quote StructDef
        'ResourceBucket $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ResourceBucket (:topics) (:replies)
          :examples $ []
          :schema $ quote EnumDef
        'id->string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn id->string (data)
            js-ffi.contract/expect-string |id->string $ js/String data
          :examples $ []
          :schema $ quote $ Fn ItemId (-> String) (:features :js-ffi)
        'json->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn json->state-value (v)
            match v
              (:null) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:array xs) (map xs json->state-value)
              (:object m)
                foldl
                  .to-list $ keys m
                  assert-type ({}) (Map Tag respo.schema/StateValue)
                  fn (acc k)
                    assoc acc (to-tag k)
                      json->state-value $ .unwrap $ &map:get m k
          :examples $ []
          :schema $ quote $ Fn JsonValue (-> respo.schema/StateValue)
        'read-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-field (data field)
            match data
              (Map m)
                match (get m field)
                  (:some v) v
                  (:none) None
              _ None
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue Tag (-> respo.schema/StateValue)
        'read-field-opt $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-field-opt (data field)
            match data
              (Map m) (get m field)
              _ None
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue Tag
            -> $ Option respo.schema/StateValue
        'read-kids $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-kids (data)
            match (read-field-opt data :kids)
              (:some v)
                match v
                  (List xs)
                    decode-map-as xs $ List app.schema/ItemId
                  _ $ []
              (:none) ([])
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue
            -> $ List ItemId
            :open :decode
        'read-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-string (data field)
            match (read-field-opt data field)
              (:some v)
                match v
                  (String s) s
                  (Number n) (str n)
                  (Tag t) (str t)
                  (Bool b) (str b)
                  _ |
              (:none) |
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue Tag (-> String)
        'set-js-string! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn set-js-string! (target field value) (calcit.js/aset target field value) &unit
          :examples $ []
          :schema $ quote $ Fn JsObject String String (-> Unit) (:features :js-ffi)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            {}
              :states $ {}
              :router $ {} (:name :home)
                :data $ []
              :highlighted None
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ js-ffi.contract :as contract
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s) (update-states store cursor s)
              (:content c) (assoc store :content c)
              (:router coord)
                assoc store :router $ respo.schema/state-value $ {} (:data coord)
              (:router-after idx reply-id)
                update store :router $ fn (router)
                  let
                      router-data $ decode-map-as router $ Map Tag Dynamic
                      coord $ match (get router-data :data)
                        (:some v)
                          decode-map-as v $ List app.schema/ItemId
                        (:none) ([])
                    respo.schema/state-value $ {} $ :data
                      conj
                        slice coord 0 $ Some $ inc idx
                        , reply-id
              (:hydrate-storage d) d
              (:highlight d)
                assoc store :highlighted $ respo.schema/state-value d
              _ store
          :examples $ []
          :schema $ quote $ Fn (Map Tag respo.schema/StateValue) app.schema/Op String Number
            -> $ Map Tag respo.schema/StateValue
            :features :js-ffi
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :refer $ update-states
