import lustre/attribute
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import shared.{type Shared}

pub type Model {
  Model
}

pub type Msg

pub fn init(_shared: Shared) -> #(Model, Effect(Msg)) {
  #(Model, effect.none())
}

pub fn update(_model: Model, _msg: Msg) -> #(Model, Effect(Msg)) {
  #(Model, effect.none())
}

pub fn view(_model: Model) -> Element(Msg) {
  html.p([attribute.class("text-teal-400 font-bold")], [html.text("Home")])
}
