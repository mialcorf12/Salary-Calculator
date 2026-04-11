# Calculadora Salarial LWC

## Descripción

La Calculadora Salarial es un Lightning Web Component que permite calcular el salario neto después de deducciones fiscales y de seguridad social para Costa Rica y Estados Unidos, soportando modalidades de empleo asalariado y freelance.

## Características

- **Cálculos para Costa Rica**:
  - Empleados asalariados: CCSS (9.17%) + Renta progresiva
  - Trabajadores independientes: CCSS (12.55%) + Renta anual progresiva

- **Cálculos para Estados Unidos**:
  - Empleados asalariados: Social Security (6.2%) + Medicare (1.45%) + Federal Tax + Florida (sin impuesto estatal)
  - Trabajadores independientes: Dos escenarios (1099 y LLC)

- **Actualización automática**: Los rangos fiscales se verifican y actualizan automáticamente cada 24 horas

- **Interfaz responsiva**: Funciona en desktop y mobile

## Componentes Incluidos

### Apex Classes
- `TaxCalculationService`: Lógica de cálculo de impuestos
- `TaxDataUpdateService`: Servicio de actualización automática
- `SalaryCalculatorController`: Controlador para el LWC

### Lightning Web Component
- `calculadoraSalarial`: Componente principal con interfaz de usuario

### Metadata
- `Tax_Bracket__mdt`: Custom Metadata Type para rangos fiscales
- `Tax_Data_Update_Log__c`: Custom Setting para registro de actualizaciones
- `Calculadora_Salarial_App`: Lightning App
- `Calculadora_Salarial_Tab`: Tab de navegación
- `Calculadora_Salarial_Page`: Lightning Page
- `Calculadora_Salarial_Access`: Permission Set

## Instrucciones de Deployment

### Prerequisitos
- Salesforce CLI instalado
- Acceso a una org de Salesforce (scratch org, sandbox o producción)

### Pasos de Deployment

1. **Autenticar con la org**:
```bash
sf org login web --alias myorg
```

2. **Desplegar todos los componentes**:
```bash
sf project deploy start --manifest manifest/package.xml --target-org myorg
```

O desplegar todo el directorio:
```bash
sf project deploy start --source-dir force-app/main/default --target-org myorg
```

3. **Asignar el Permission Set a usuarios**:
```bash
sf org assign permset --name Calculadora_Salarial_Access --target-org myorg
```

O desde la interfaz de Salesforce:
- Setup → Users → Permission Sets
- Seleccionar "Calculadora Salarial Access"
- Click en "Manage Assignments"
- Agregar usuarios

### Deployment a Scratch Org

1. **Crear scratch org**:
```bash
sf org create scratch --definition-file config/project-scratch-def.json --alias calc-scratch --set-default
```

2. **Desplegar**:
```bash
sf project deploy start --source-dir force-app/main/default
```

3. **Asignar permisos**:
```bash
sf org assign permset --name Calculadora_Salarial_Access
```

4. **Abrir la org**:
```bash
sf org open
```

## Configuración Inicial

### Verificar Custom Metadata Records

Los registros de Custom Metadata para rangos fiscales deben estar creados. Verificar en:
- Setup → Custom Metadata Types → Tax Bracket → Manage Records

Deben existir registros para:
- Costa Rica - Employee - Income Tax (múltiples rangos)
- Costa Rica - Employee - CCSS
- Costa Rica - Freelance - Income Tax (múltiples rangos)
- Costa Rica - Freelance - CCSS
- United States - Employee - Income Tax (múltiples rangos)
- United States - Employee - Social Security
- United States - Employee - Medicare
- United States - Freelance - Self-Employment Tax
- United States - Freelance - Corporate Tax

### Inicializar Custom Setting

El Custom Setting `Tax_Data_Update_Log__c` se inicializará automáticamente en el primer uso del componente.

## Uso del Componente

1. **Acceder a la aplicación**:
   - Abrir el App Launcher
   - Buscar "Calculadora Salarial"
   - Click en la app

2. **Usar la calculadora**:
   - Seleccionar País (Costa Rica o Estados Unidos)
   - Ingresar Salario Bruto
   - Seleccionar Frecuencia de Pago (Mensual o Anual)
   - Seleccionar Tipo de Posición (Asalariado o Freelance)
   - Click en "Calcular Salario Neto"

3. **Ver resultados**:
   - El salario neto se muestra destacado
   - Desglose detallado de deducciones
   - Para USA Freelance: comparación lado a lado de escenarios 1099 y LLC
   - Información de rangos fiscales en la parte inferior

## Actualización de Rangos Fiscales

Los rangos fiscales se actualizan automáticamente:
- Al cargar el componente, se verifica si han pasado más de 24 horas
- Si es necesario, se ejecuta la actualización
- La fecha de última actualización se muestra en la sección de información

Para actualizar manualmente los rangos fiscales:
- Setup → Custom Metadata Types → Tax Bracket → Manage Records
- Editar los registros existentes o crear nuevos

## Troubleshooting

### El componente no aparece en el App Launcher
- Verificar que el Permission Set esté asignado al usuario
- Verificar que la App esté activa

### Error al calcular
- Verificar que existan registros de Custom Metadata para el país y tipo de empleo seleccionados
- Verificar que el salario ingresado sea un número positivo

### Los rangos fiscales no se muestran
- Verificar que existan registros de Custom Metadata
- Verificar permisos de lectura en el Custom Metadata Type

## Estructura de Archivos

```
force-app/main/default/
├── applications/
│   └── Calculadora_Salarial_App.app-meta.xml
├── classes/
│   ├── SalaryCalculatorController.cls
│   ├── SalaryCalculatorController.cls-meta.xml
│   ├── TaxCalculationService.cls
│   ├── TaxCalculationService.cls-meta.xml
│   ├── TaxDataUpdateService.cls
│   └── TaxDataUpdateService.cls-meta.xml
├── customMetadata/
│   └── [Registros de Tax_Bracket__mdt]
├── flexipages/
│   └── Calculadora_Salarial_Page.flexipage-meta.xml
├── lwc/
│   └── calculadoraSalarial/
│       ├── calculadoraSalarial.html
│       ├── calculadoraSalarial.js
│       ├── calculadoraSalarial.js-meta.xml
│       └── calculadoraSalarial.css
├── objects/
│   ├── Tax_Bracket__mdt/
│   └── Tax_Data_Update_Log__c/
├── permissionsets/
│   └── Calculadora_Salarial_Access.permissionset-meta.xml
└── tabs/
    └── Calculadora_Salarial_Tab.tab-meta.xml
```

## Soporte

Para preguntas o problemas, contactar al equipo de desarrollo.

## Licencia

Propiedad de la organización. Todos los derechos reservados.
