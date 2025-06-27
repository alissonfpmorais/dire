import flags.{type Flags}
import lustre/attribute
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html

pub type Model {
  Model
}

pub type Msg

pub fn init(_flags: Flags) -> #(Model, Effect(Msg)) {
  #(Model, effect.none())
}

pub fn update(_model: Model, _msg: Msg) -> #(Model, Effect(Msg)) {
  #(Model, effect.none())
}

pub fn view(_model: Model) -> Element(Msg) {
  html.p([attribute.class("text-teal-400 font-bold")], [html.text("Room")])
}
