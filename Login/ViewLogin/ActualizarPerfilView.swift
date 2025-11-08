import SwiftUI
import CoreData
import Combine

// Extensiones para manejar relaciones
extension Usuario {
    var contactosArray: [ContactoEmergencia] {
        let set = contactos as? Set<ContactoEmergencia> ?? []
        return set.sorted { $0.nombreFamiliar ?? "" < $1.nombreFamiliar ?? "" }
    }

    func agregarContacto(_ contacto: ContactoEmergencia) {
        contacto.usuario = self
    }
}


final class PerfilViewModel: ObservableObject {
    @Published var usuario: Usuario
    @Published var contactos: [ContactoEmergencia]
    @Published var mostrandoAlerta: Bool = false
    @Published var alertaMensaje: String = ""

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, usuario: Usuario) {
        self.context = context
        self.usuario = usuario
        self.contactos = usuario.contactosArray
    }

    var datosValidos: Bool {
        !(usuario.nombre?.trimmingCharacters(in: .whitespaces).isEmpty ?? true) &&
        !(usuario.apellidoPaterno?.trimmingCharacters(in: .whitespaces).isEmpty ?? true) &&
        (usuario.correo?.contains("@") ?? false) &&
        ((usuario.password?.count ?? 0) >= 6)
    }

    func agregarContacto() {
        let nuevo = ContactoEmergencia(context: context)
        nuevo.id = UUID()
        usuario.agregarContacto(nuevo)
        contactos.append(nuevo)
    }

    func eliminarContacto(at offsets: IndexSet) {
        for index in offsets {
            let contacto = contactos[index]
            context.delete(contacto)
        }
        contactos.remove(atOffsets: offsets)
    }

    func guardarCambios() {
        do {
            try context.save()
            alertaMensaje = "Datos guardados correctamente"
            mostrandoAlerta = true
        } catch {
            alertaMensaje = "Error al guardar: \(error.localizedDescription)"
            mostrandoAlerta = true
        }
    }
}

// Vista
import SwiftUI
import CoreData

struct ActualizarPerfilView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var vm: PerfilViewModel
    @Environment(\.presentationMode) private var presentationMode

    init(usuario: Usuario) {
        let vm = PerfilViewModel(context: usuario.managedObjectContext!, usuario: usuario)
        self.vm = vm
    }

    var body: some View {
        ZStack {
          
            Image("FondoPerfil")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            

            Form {
                Section(header: Text("Información personal")) {
                    TextField("Nombre", text: Binding(get: { vm.usuario.nombre ?? "" }, set: { vm.usuario.nombre = $0 }))
                    TextField("Apellido paterno", text: Binding(get: { vm.usuario.apellidoPaterno ?? "" }, set: { vm.usuario.apellidoPaterno = $0 }))
                    TextField("Apellido materno", text: Binding(get: { vm.usuario.apellidoMaterno ?? "" }, set: { vm.usuario.apellidoMaterno = $0 }))
                    TextField("Correo", text: Binding(get: { vm.usuario.correo ?? "" }, set: { vm.usuario.correo = $0 }))
                        .foregroundColor(.white)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("CURP", text: Binding(get: { vm.usuario.curp ?? "" }, set: { vm.usuario.curp = $0 }))
                        .autocapitalization(.allCharacters)
                        .foregroundColor(.white)
                    TextField("Teléfono", text: Binding(get: { vm.usuario.telefono ?? "" }, set: { vm.usuario.telefono = $0 }))
                        .keyboardType(.phonePad)
                        .foregroundColor(.white)
                    SecureField("Contraseña (mín 6)", text: Binding(get: { vm.usuario.password ?? "" }, set: { vm.usuario.password = $0 }))
                }.foregroundColor(.white)
                .listRowBackground(Color.clear)

                Section(header: Text("Contactos de emergencia")
                    .foregroundColor(.white)) {
                    if vm.contactos.isEmpty {
                        Text("No hay contactos agregados")
                            .foregroundColor(.white)
                    }

            
                    ForEach(vm.contactos, id: \.id) { contacto in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Nombre", text: Binding(get: { contacto.nombreFamiliar ?? "" }, set: { contacto.nombreFamiliar = $0 }))
                            TextField("Parentesco", text: Binding(get: { contacto.parentesco ?? "" }, set: { contacto.parentesco = $0 }))
                            TextField("Teléfono", text: Binding(get: { contacto.telefono ?? "" }, set: { contacto.telefono = $0 }))
                                .keyboardType(.phonePad)
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete(perform: vm.eliminarContacto)

                    Button(action: vm.agregarContacto) {
                        Label("Agregar contacto", systemImage: "plus.circle.fill")
                            .foregroundColor(.white)
                    }
                }
                .listRowBackground(Color.clear)

                Section {
                    Button(action: { vm.guardarCambios() }) {
                        HStack {
                            Spacer()
                            Text("Guardar cambios").bold()
                                .foregroundColor(.white)
                            Spacer()
                        }
                    }
                    .disabled(!vm.datosValidos)
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .navigationTitle("Actualizar perfil")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                   Button("Cerrar") { presentationMode.wrappedValue.dismiss() }
                }
            }
            .alert(isPresented: $vm.mostrandoAlerta) {
                Alert(title: Text("Atención"),
                      message: Text(vm.alertaMensaje),
                      dismissButton: .default(Text("OK")))
            }
        }
    }
}
