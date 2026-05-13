-----------------------------------------------------------------------------
{-# LANGUAGE CPP #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}

-----------------------------------------------------------------------------
module Main where

-----------------------------------------------------------------------------
import Data.Maybe (fromMaybe)
import Greeting
import Music
import Miso
import Miso.CSS (StyleSheet)
import qualified Miso.CSS as CSS
import Miso.Html.Element as H
import Miso.Html.Event as E
import Miso.Html.Property as P
import Miso.Lens

-----------------------------------------------------------------------------
data Model = Model
  { _counter :: Int
  , _ipText  :: Maybe MisoString
  } deriving (Show, Eq)

counter :: Lens Model Int
counter = lens _counter $ \m x -> m { _counter = x }

ipText :: Lens Model (Maybe MisoString)
ipText = lens _ipText $ \m x -> m { _ipText = x }

data Action
  = AddOne
  | SubtractOne
  | SayHelloWorld
  | SayGreeting
  | FetchIp
  | GotIp MisoString
  | GotErr MisoString
  deriving (Show, Eq)

-----------------------------------------------------------------------------
#ifdef WASM
#ifndef INTERACTIVE
foreign export javascript "hs_start" main :: IO ()
#endif
#endif
-----------------------------------------------------------------------------
main :: IO ()
#ifdef INTERACTIVE
main = reload defaultEvents app
#else
main = startApp defaultEvents app
#endif
-----------------------------------------------------------------------------
app :: App Model Action
app =
  (component (Model 0 Nothing) updateModel viewModel)
    { styles = [Sheet sheet]
    }

-----------------------------------------------------------------------------
updateModel :: Action -> Effect parent Model Action
updateModel = \case
  AddOne ->
    counter += 1
  SubtractOne ->
    counter -= 1
  SayHelloWorld ->
    io_ (consoleLog "Hello World!")
  SayGreeting ->
    io_ (consoleLog (ms helloWorld))
  FetchIp ->
    getText "https://api.ipify.org" [] (GotIp . body) (GotErr . fromMaybe "unknown error" . errorMessage :: Response MisoString -> Action)
  GotIp ip ->
    ipText ?= ip
  GotErr err ->
    io_ (consoleLog err)

-----------------------------------------------------------------------------
viewModel :: Model -> View Model Action
viewModel m =
  H.div_
    [P.class_ "counter-container"]
    [ H.h1_
        [ P.class_ "counter-title"
        ]
        [ "🍜 Miso sampler"
        ],
      H.div_
        [ P.class_ "counter-display"
        ]
        [ text (ms (_counter m))
        ],
      H.div_
        [ P.class_ "buttons-container"
        ]
        [ H.button_
            [ E.onClick AddOne,
              P.class_ "decrement-btn"
            ]
            [text "+"],
          H.button_
            [ E.onClick SubtractOne,
              P.class_ "increment-btn"
            ]
            [text "-"]
        ],
      H.button_
        [ E.onClick SayGreeting,
          P.class_ "greeting-btn"
        ]
        [text "Say Hello"],
      H.button_
        [ E.onClick FetchIp,
          P.class_ "greeting-btn"
        ]
        [text "Fetch IP"],
      H.p_
        []
        [ text (fromMaybe "No IP fetched yet" (_ipText m))
        ],
      H.pre_
        []
        [ text (ms (printLilyPond MusicalPhrase))
        ]
    ]

-----------------------------------------------------------------------------
sheet :: StyleSheet
sheet =
  CSS.sheet_
    [ CSS.selector_
        ":root"
        [ "--primary-color" =: "#4a6bff",
          "--primary-hover" =: "#3451d1",
          "--secondary-color" =: "#ff4a6b",
          "--secondary-hover" =: "#d13451",
          "--background" =: "#f7f9fc",
          "--text-color" =: "#333",
          "--shadow" =: "0 4px 10px rgba(0, 0, 0, 0.1);",
          "--transition" =: "all 0.3s ease;"
        ],
      CSS.selector_
        "body"
        [ CSS.fontFamily "'Segoe UI', Tahoma, Geneva, Verdana, sans-serif",
          CSS.display "flex",
          CSS.justifyContent "center",
          CSS.alignItems "center",
          CSS.height "100vh",
          CSS.margin "0",
          CSS.backgroundColor (CSS.var "background"),
          CSS.color (CSS.var "text-color")
        ],
      CSS.selector_
        ".counter-container"
        [ CSS.backgroundColor CSS.white,
          CSS.padding (CSS.rem 2),
          CSS.borderRadius (CSS.px 12),
          CSS.boxShadow "shadow",
          CSS.textAlign "center"
        ],
      CSS.selector_
        ".counter-display"
        [ CSS.fontSize "5rem",
          CSS.fontWeight "bold",
          CSS.margin "1CSS.rem 0",
          CSS.transition "var(--transition)"
        ],
      CSS.selector_
        ".buttons-container"
        [ CSS.display "flex",
          CSS.gap "1rem",
          CSS.justifyContent "center",
          CSS.marginTop "1.5rem"
        ],
      CSS.selector_
        "button"
        [ CSS.fontSize "1.5rem",
          CSS.width "3rem",
          CSS.height "3rem",
          CSS.border "none",
          CSS.borderRadius "50%",
          CSS.cursor "pointer",
          CSS.transition "var(--transition)",
          CSS.color CSS.white,
          CSS.display "flex",
          CSS.alignItems "center",
          CSS.justifyContent "center"
        ],
      CSS.selector_
        ".increment-btn"
        [ CSS.backgroundColor (CSS.var "primary-color")
        ],
      CSS.selector_
        ".increment-btn:hover"
        [ CSS.backgroundColor (CSS.var "primary-hover"),
          CSS.transform "translateY(-2px)"
        ],
      CSS.selector_
        ".decrement-btn"
        [ CSS.backgroundColor (CSS.var "secondary-color")
        ],
      CSS.selector_
        ".decrement-btn:hover"
        [ CSS.backgroundColor (CSS.var "secondary-hover"),
          CSS.transform "translateY(-2px)"
        ],
      CSS.selector_
        ".greeting-btn"
        [ CSS.backgroundColor (CSS.hex "#2ecc71"),
          CSS.color CSS.white,
          CSS.border "none",
          CSS.borderRadius (CSS.px 8),
          CSS.padding "0.5rem 1.2rem",
          CSS.fontSize "1rem",
          CSS.cursor "pointer",
          CSS.marginTop "1rem",
          CSS.transition "var(--transition)"
        ],
      CSS.selector_
        ".greeting-btn:hover"
        [ CSS.backgroundColor (CSS.hex "#27ae60"),
          CSS.transform "translateY(-2px)"
        ],
      CSS.keyframes_
        "pulse"
        [ CSS.pct 0
            =: [ CSS.transform "scale(1)"
               ],
          CSS.pct 50
            =: [ CSS.transform "scale(1.1)"
               ],
          CSS.pct 100
            =: [ CSS.transform "scale(1)"
               ]
        ],
      CSS.selector_
        ".counter-display.animate"
        [ CSS.animation "pulse 0.3s ease"
        ],
      CSS.media_
        "(max-width: 480px)"
        [ ".counter-container"
            =: [ CSS.padding (CSS.rem 1.5)
               ],
          ".counter-display"
            =: [ CSS.fontSize (CSS.rem 3)
               ],
          "button"
            =: [ CSS.fontSize (CSS.rem 1.2),
                 CSS.width (CSS.rem 2.5),
                 CSS.width (CSS.rem 2.5)
               ]
        ]
    ]

-----------------------------------------------------------------------------
