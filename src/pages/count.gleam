import flags.{type Flags}
import gleam/int
import lustre
import lustre/effect
import lustre/element
import lustre/element/html
import lustre/event
import plinth/javascript/global

pub type Model {
  Model(count: Int, temp: Int)
}

pub type Msg {
  Inc
  Dec
  IncTemp
}

pub fn init(_flags: Flags) -> #(Model, effect.Effect(Msg)) {
  #(Model(0, 0), tick(1000))
}

fn tick(time_ms: Int) -> effect.Effect(Msg) {
  use dispatch <- effect.from
  global.set_interval(time_ms, fn() { dispatch(IncTemp) })

  Nil
}

pub fn update(model: Model, msg: Msg) -> #(Model, effect.Effect(Msg)) {
  case msg {
    Inc -> #(Model(..model, count: model.count + 1), effect.none())
    Dec -> #(Model(..model, count: model.count - 1), effect.none())
    IncTemp -> #(Model(..model, temp: model.temp + 1), effect.none())
  }
}

pub fn view(model: Model) -> element.Element(Msg) {
  html.main([], [
    html.div([], [
      html.button([event.on_click(Dec)], [html.text("-")]),
      html.p([], [html.text(int.to_string(model.count))]),
      html.button([event.on_click(Inc)], [html.text("+")]),
    ]),
    html.div([], [html.span([], [html.text(int.to_string(model.temp))])]),
  ])
}
