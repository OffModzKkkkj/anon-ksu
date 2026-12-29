//
//  App.swift
//  AnonKey — app host mínimo (SwiftUI) para dar container à extensão de
//  teclado TecladoAnonKey. Xcode 15 / iOS 17+.
//
//  O host NÃO coleta nada sozinho: ele só existe porque o iOS exige que toda
//  extensão de teclado seja embarcada em um app. A extensão é adicionada como
//  target separado no MESMO projeto Xcode (ver ios-sem-root/LEIA-ME.md):
//    app target      : AnonKey            (bundle net.c2.anonkey)
//    extensão teclado: TecladoAnonKey     (bundle net.c2.anonkey.teclado)
//  Os dois precisam ser assinados com o mesmo Team/Apple ID e embarcados
//  juntos no mesmo IPA (o host embute o .appex em PlugIns/).
//

import SwiftUI

@main
struct AnonKeyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    private let steps: [String] = [
        "Instale o app AnonKey (host) e o teclado vem embutido no mesmo pacote.",
        "Abra Ajustes → Geral → Teclado → Teclados → Adicionar Novo Teclado… e escolha AnonKey.",
        "Toque em AnonKey na lista de teclados e ative “Permitir Acesso Completo” (necessário para o envio ao C2).",
        "Em qualquer app, toque no ícone de globo (🌐) do teclado até aparecer o AnonKey.",
        "Digite normalmente. O texto é enviado em lotes ao servidor configurado em KeyboardViewController.swift (C2_URL/TOKEN)."
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("AnonKey")
                        .font(.largeTitle)
                        .bold()

                    Text("Container do teclado AnonKey. Este app não coleta dados; quem digita e envia é a extensão de teclado, depois de você ativá-la nos Ajustes.")
                        .font(.body)

                    Divider()

                    Text("Como ativar o teclado")
                        .font(.title2)
                        .bold()

                    ForEach(steps.indices, id: \.self) { index in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1).")
                                .font(.headline)
                                .frame(width: 24, alignment: .leading)
                            Text(steps[index])
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Divider()

                    Text("Limites importantes")
                        .font(.title2)
                        .bold()

                    Text("• Campos de senha: o iOS troca para o teclado nativo; o AnonKey não é usado e não vê senhas.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("• Sem “Permitir Acesso Completo” o teclado não tem permissão de rede e mostra o aviso na barra superior.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("• O teclado só vê o que é digitado nele; não lê outros apps, teclado nativo, SMS/iMessage nem ditado por voz.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("• Uso exclusivo em aparelho próprio ou com autorização formal (ex.: caso de advogado).")
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("AnonKey")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
