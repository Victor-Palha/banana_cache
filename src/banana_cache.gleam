import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import input.{input}

pub fn main() {
  io.println("=== Key-Value Store (Memória) ===")
  io.println("Comandos:")
  io.println("  SET <chave> <valor>  - Armazenar valor")
  io.println("  GET <chave>          - Recuperar valor")
  io.println("  DEL <chave>          - Remover chave")
  io.println("  LIST                 - Listar todas as chaves")
  io.println("  EXIT                 - Sair")
  io.println("================================")

  loop(dict.new())
}

fn loop(store: dict.Dict(String, String)) {
  let assert Ok(my_input) = input(prompt: "> ")

  case string.trim(my_input) {
    "" -> loop(store)

    "EXIT" -> io.println("Até logo!")

    "LIST" -> {
      case dict.size(store) {
        0 -> io.println("Nenhuma chave armazenada.")
        size -> {
          io.println("Chaves armazenadas (" <> int.to_string(size) <> "):")
          dict.keys(store)
          |> list.each(fn(key) { io.println("  • " <> key) })
        }
      }
      loop(store)
    }

    input -> {
      let parts = string.split(input, on: " ")
      case parts {
        ["SET", key, ..rest] -> {
          case rest {
            [] -> {
              io.println("Erro: Valor não especificado!")
              let prev_store = store
              loop(prev_store)
            }
            _ -> {
              let value = string.join(rest, with: " ")
              let new_store = dict.insert(store, key, value)
              io.println("✓ Armazenado: " <> key <> " = " <> value)
              loop(new_store)
            }
          }
        }

        ["GET", key] -> {
          case dict.get(store, key) {
            Ok(value) -> io.println(value)
            Error(Nil) -> io.println("Chave não encontrada: " <> key)
          }
          loop(store)
        }

        ["DEL", key] -> {
          case dict.get(store, key) {
            Ok(_) -> {
              let new_store = dict.delete(store, key)
              io.println("✓ Chave removida: " <> key)
              loop(new_store)
            }
            Error(Nil) -> {
              io.println("Chave não encontrada: " <> key)
              loop(store)
            }
          }
        }

        _ -> {
          io.println("Comando inválido! Comandos: SET, GET, DEL, LIST, EXIT")
          loop(store)
        }
      }
    }
  }
}
