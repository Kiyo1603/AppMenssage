import CoreData
import Foundation

class UsuarioRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    // Obtener usuario por correo
    func obtenerUsuario(correo: String) -> Usuario? {
        let request: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        request.predicate = NSPredicate(format: "correo == %@", correo)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    // Actualizar contraseña
    func actualizarPassword(correo: String, newPassword: String) -> Bool {
        guard let usuario = obtenerUsuario(correo: correo) else { return false }
        usuario.password = newPassword
        do {
            try context.save()
            return true
        } catch {
            print("❌ Error al actualizar contraseña: \(error.localizedDescription)")
            return false
        }
    }

    // Registrar usuario con contactos dinámicos
    func registrarUsuario(nombre: String,
                          apellidoPaterno: String,
                          apellidoMaterno: String,
                          curp: String,
                          correo: String,
                          password: String,
                          telefono: String,
                          contactos: [ContactoEmergenciaModel]) throws {
        
        let usuario = Usuario(context: context)
        usuario.id = UUID()
        usuario.nombre = nombre
        usuario.apellidoPaterno = apellidoPaterno
        usuario.apellidoMaterno = apellidoMaterno
        usuario.curp = curp
        usuario.correo = correo
        usuario.password = password
        usuario.telefono = telefono

        // Crear contactos y asociarlos al usuario
        for contactoModel in contactos {
            let contacto = ContactoEmergencia(context: context)
            contacto.id = UUID()
            contacto.nombreFamiliar = contactoModel.nombreFamiliar
            contacto.parentesco = contactoModel.parentesco
            contacto.telefono = contactoModel.telefono
            contacto.usuario = usuario
        }

        // Guardar cambios en Core Data
        do {
            try context.save()
            print("✅ Usuario y contactos registrados correctamente")
        } catch {
            print("❌ Error al guardar usuario y contactos: \(error.localizedDescription)")
            throw error
        }
    

        try context.save()
    }

    // Obtener contactos de emergencia de un usuario
    func obtenerContactosDe(usuario: Usuario) -> [ContactoEmergencia] {
        let request: NSFetchRequest<ContactoEmergencia> = ContactoEmergencia.fetchRequest()
        request.predicate = NSPredicate(format: "usuario == %@", usuario)
        return (try? context.fetch(request)) ?? []
    }
    
    func iniciarSesion(correo: String, password: String) -> Usuario? {
        let request: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        request.predicate = NSPredicate(format: "correo == %@ AND password == %@", correo, password)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("❌ Error al iniciar sesión:", error.localizedDescription)
            return nil
        }
    }

}
