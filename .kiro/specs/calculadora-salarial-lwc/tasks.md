# Implementation Plan: Calculadora Salarial LWC

## Overview

Este plan de implementación desglosa la construcción de la Calculadora Salarial LWC en tareas incrementales y ejecutables. El componente calcula salarios netos después de deducciones fiscales para Costa Rica y Estados Unidos, soportando modalidades de empleo asalariado y freelance.

La implementación sigue una arquitectura modular con Custom Metadata Types para datos fiscales, clases Apex para lógica de negocio, y un Lightning Web Component para la interfaz de usuario. Incluye actualización automática diaria de datos fiscales y validación completa de entradas.

## Tasks

- [x] 1. Configurar estructura de datos y metadatos
  - [x] 1.1 Crear Custom Metadata Type Tax_Bracket__mdt
    - Crear archivo `force-app/main/default/objects/Tax_Bracket__mdt/Tax_Bracket__mdt.object-meta.xml`
    - Definir campos: Country__c, Employment_Type__c, Tax_Type__c, Min_Income__c, Max_Income__c, Rate__c, Description__c, Effective_Date__c, Order__c
    - _Requirements: 10.1, 10.2_
  
  - [x] 1.2 Crear Custom Setting Tax_Data_Update_Log__c
    - Crear archivo `force-app/main/default/objects/Tax_Data_Update_Log__c/Tax_Data_Update_Log__c.object-meta.xml`
    - Definir como Hierarchy Custom Setting
    - Definir campos: Last_Update_Timestamp__c, Update_Status__c, Error_Message__c
    - _Requirements: 12.7_
  
  - [x] 1.3 Crear registros de Custom Metadata para rangos fiscales
    - Crear registros para Costa Rica Employee (Income Tax y CCSS):
      - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
      - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente
    - Crear registros para Costa Rica Freelance (Income Tax y CCSS):
      - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
      - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente
    - Crear registros para USA Employee (Federal Tax, Social Security, Medicare)
    - Crear registros para USA Freelance (Self-Employment Tax, Corporate Tax)
    - _Requirements: 10.1, 10.2, 10.3_

- [ ] 2. Implementar clases Apex de servicio
  - [ ] 2.1 Crear clase TaxCalculationService con clases helper
    - Crear archivo `force-app/main/default/classes/TaxCalculationService.cls`
    - Implementar clase CalculationResult con propiedades para resultados
    - Implementar clase DeductionItem para detalles de deducciones
    - Implementar clase TaxBracketDetail para detalles de rangos fiscales
    - _Requirements: 2.5, 3.5, 5.4_
  
  - [ ] 2.2 Implementar método calculateCostaRicaEmployee
    - Implementar cálculo de CCSS para empleados costarricenses
    - Implementar cálculo de renta usando tramos progresivos:
      - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
      - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente
    - Calcular salario neto y generar desglose detallado
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6_
  
  - [ ]* 2.3 Escribir property test para calculateCostaRicaEmployee
    - **Property 8: Costa Rica Employee CCSS Calculation**
    - **Valida: Requirements 2.1**
  
  - [ ]* 2.4 Escribir property test para cálculo de renta Costa Rica
    - **Property 5: Progressive Tax Bracket Application**
    - **Valida: Requirements 2.2, 10.3**
  
  - [ ] 2.5 Implementar método calculateCostaRicaFreelance
    - Implementar cálculo de CCSS para trabajadores independientes
    - Implementar cálculo de renta usando tramos progresivos:
      - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
      - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente
    - Calcular salario neto y generar desglose detallado
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6_
  
  - [ ]* 2.6 Escribir property test para calculateCostaRicaFreelance
    - **Property 9: Costa Rica Freelance CCSS Calculation**
    - **Valida: Requirements 3.1**
  
  - [ ] 2.7 Implementar método calculateUSAEmployee
    - Implementar cálculo de Social Security y Medicare
    - Implementar cálculo de federal income tax
    - Aplicar regla de Florida (no state income tax)
    - Calcular salario neto y generar desglose detallado
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_
  
  - [ ]* 2.8 Escribir property test para calculateUSAEmployee
    - **Property 10: USA Employee Social Security Calculation**
    - **Property 11: USA Employee Federal Tax Calculation**
    - **Property 12: Florida No State Tax**
    - **Valida: Requirements 5.1, 5.2, 5.3**
  
  - [ ] 2.9 Implementar método calculateUSAFreelance
    - Implementar cálculo para escenario 1099 (Self-Employment Tax)
    - Implementar cálculo para escenario LLC (Corporate Tax)
    - Retornar dos valores de salario neto con desgloses separados
    - _Requirements: 4.1, 4.2, 4.3, 4.5_
  
  - [ ]* 2.10 Escribir property test para calculateUSAFreelance
    - **Property 4: USA Freelance Dual Scenarios**
    - **Property 13: USA Freelance 1099 Tax Calculation**
    - **Property 14: USA Freelance LLC Tax Calculation**
    - **Valida: Requirements 4.1, 4.2, 4.3, 4.5**
  
  - [ ]* 2.11 Escribir unit tests para TaxCalculationService
    - Test casos específicos con salarios conocidos
    - Test casos límite (salario mínimo, máximo, valores frontera)
    - Test comportamiento de redondeo
    - Test que salario neto nunca sea negativo
    - _Requirements: 10.4, 10.5_

- [ ] 3. Checkpoint - Validar servicios de cálculo
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 4. Implementar servicio de actualización de datos fiscales
  - [ ] 4.1 Crear clase TaxDataUpdateService
    - Crear archivo `force-app/main/default/classes/TaxDataUpdateService.cls`
    - Implementar método shouldUpdate() para verificar timestamp
    - Implementar método logUpdateTimestamp() para registrar actualizaciones
    - _Requirements: 12.1, 12.7_
  
  - [ ] 4.2 Implementar método updateTaxBrackets
    - Implementar lógica de actualización de rangos fiscales
    - Actualizar datos para todos los países soportados
    - Manejar errores y continuar con datos existentes en caso de fallo
    - _Requirements: 12.2, 12.4, 12.6_
  
  - [ ]* 4.3 Escribir property test para actualización automática
    - **Property 28: Update Check on Load**
    - **Property 29: Update Trigger After 24 Hours**
    - **Property 30: Update Rate Limiting**
    - **Valida: Requirements 12.1, 12.2, 12.3**
  
  - [ ]* 4.4 Escribir unit tests para TaxDataUpdateService
    - Test shouldUpdate retorna true cuando han pasado >24 horas
    - Test shouldUpdate retorna false cuando han pasado <24 horas
    - Test updateTaxBrackets actualiza todos los países
    - Test logUpdateTimestamp registra timestamp correcto
    - Test manejo de errores cuando actualización falla
    - _Requirements: 12.1, 12.2, 12.3, 12.6, 12.7_

- [ ] 5. Implementar Apex Controller
  - [ ] 5.1 Crear clase SalaryCalculatorController
    - Crear archivo `force-app/main/default/classes/SalaryCalculatorController.cls`
    - Crear clase wrapper TaxBracketWrapper con propiedades @AuraEnabled
    - _Requirements: 9.1, 9.2_
  
  - [ ] 5.2 Implementar método getTaxBrackets
    - Implementar query a Tax_Bracket__mdt filtrando por país y tipo de empleo
    - Marcar como @AuraEnabled(cacheable=true)
    - Retornar lista de TaxBracketWrapper
    - _Requirements: 10.1, 10.2_
  
  - [ ] 5.3 Implementar método getLastUpdateTimestamp
    - Implementar query a Tax_Data_Update_Log__c
    - Marcar como @AuraEnabled(cacheable=true)
    - Retornar DateTime de última actualización
    - _Requirements: 11.4, 12.1_
  
  - [ ] 5.4 Implementar método triggerTaxDataUpdate
    - Verificar si han pasado 24 horas usando TaxDataUpdateService.shouldUpdate()
    - Si es necesario, ejecutar TaxDataUpdateService.updateTaxBrackets()
    - Marcar como @AuraEnabled
    - _Requirements: 12.1, 12.2, 12.3_
  
  - [ ]* 5.5 Escribir unit tests para SalaryCalculatorController
    - Test getTaxBrackets retorna registros correctos para cada combinación país/tipo
    - Test getLastUpdateTimestamp retorna valor correcto
    - Test triggerTaxDataUpdate solo ejecuta cuando es necesario
    - Test manejo de errores para datos faltantes
    - _Requirements: 10.1, 10.2, 12.1, 12.2_

- [ ] 6. Checkpoint - Validar backend completo
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 7. Implementar Lightning Web Component
  - [ ] 7.1 Crear estructura base del LWC
    - Crear carpeta `force-app/main/default/lwc/calculadoraSalarial/`
    - Crear archivo `calculadoraSalarial.js-meta.xml` con configuración de exposición
    - Crear archivo `calculadoraSalarial.html` con template básico
    - Crear archivo `calculadoraSalarial.js` con clase base
    - Crear archivo `calculadoraSalarial.css` para estilos
    - _Requirements: 9.1, 9.2, 9.4_
  
  - [ ] 7.2 Implementar propiedades reactivas del componente
    - Definir propiedades: country, grossSalary, paymentFrequency, employmentType
    - Definir propiedades: calculationResults, taxBracketInfo, lastUpdateDate
    - Implementar getters para opciones de dropdowns
    - _Requirements: 1.1, 1.2, 1.3, 1.4_
  
  - [ ] 7.3 Implementar wire adapters
    - Implementar @wire para getTaxBrackets con parámetros reactivos
    - Implementar @wire para getLastUpdateTimestamp
    - Manejar datos y errores de wire adapters
    - _Requirements: 10.1, 10.2, 11.4_
  
  - [ ] 7.4 Implementar validación de entradas
    - Implementar método validateInputs() para validar campos requeridos
    - Implementar validación de Salario_Bruto (positivo, numérico)
    - Implementar lógica para deshabilitar botón calcular cuando campos vacíos
    - Mostrar mensajes de error específicos
    - _Requirements: 1.5, 1.6, 8.1, 8.2, 8.3, 8.4_
  
  - [ ]* 7.5 Escribir property test para validación de entradas
    - **Property 6: Positive Input Acceptance**
    - **Property 7: Invalid Input Rejection**
    - **Property 22: Required Fields Validation**
    - **Valida: Requirements 1.5, 1.6, 8.1, 8.2, 8.3**
  
  - [ ] 7.6 Implementar handlers de eventos
    - Implementar handleCountryChange para cambios de país
    - Implementar handleSalaryChange para cambios de salario
    - Implementar handleFrequencyChange para cambios de frecuencia
    - Implementar handleEmploymentTypeChange para cambios de tipo de empleo
    - _Requirements: 1.1, 1.2, 1.3, 1.4_
  
  - [ ] 7.7 Implementar método calculateSalary
    - Validar entradas antes de calcular
    - Convertir frecuencia de pago según sea necesario
    - Llamar a TaxCalculationService apropiado según país y tipo
    - Almacenar resultados en calculationResults
    - _Requirements: 2.5, 3.5, 4.3, 5.4, 6.1, 6.2_
  
  - [ ]* 7.8 Escribir property test para conversión de frecuencia
    - **Property 15: Monthly to Annual Conversion**
    - **Property 16: Annual Salary Direct Use**
    - **Property 17: Frequency Conversion Round Trip**
    - **Property 18: Output Frequency Matches Input**
    - **Valida: Requirements 6.1, 6.2, 6.3, 6.4**
  
  - [ ] 7.9 Implementar método checkForUpdates
    - Verificar timestamp de última actualización al cargar componente
    - Llamar a triggerTaxDataUpdate si han pasado >24 horas
    - Ejecutar en connectedCallback
    - _Requirements: 12.1, 12.2, 12.3_
  
  - [ ] 7.10 Implementar método formatCurrency
    - Formatear valores monetarios con 2 decimales
    - Aplicar símbolo de moneda apropiado según país
    - _Requirements: 7.2, 10.4_
  
  - [ ]* 7.11 Escribir property test para formateo de moneda
    - **Property 19: Currency Formatting**
    - **Valida: Requirements 7.2, 10.4**

- [ ] 8. Implementar template HTML del LWC
  - [ ] 8.1 Crear sección de inputs
    - Crear combobox para País con opciones Costa Rica y Estados Unidos
    - Crear input para Salario_Bruto con validación
    - Crear combobox para Frecuencia_Pago con opciones Mensual y Anual
    - Crear combobox para Tipo de Posición con opciones Asalariado y Freelance
    - Aplicar labels en español
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 7.6_
  
  - [ ] 8.2 Crear sección de resultados
    - Crear sección para mostrar Salario_Neto destacado
    - Crear sección para mostrar desglose de deducciones
    - Crear sección para mostrar detalles de rangos fiscales
    - Para USA Freelance, mostrar dos escenarios lado a lado
    - Aplicar formateo de moneda a todos los valores
    - _Requirements: 2.6, 3.6, 4.4, 5.5, 7.1, 7.2, 7.3, 7.4, 7.5_
  
  - [ ] 8.3 Crear sección Información_Rangos
    - Crear text box en la parte inferior del componente
    - Mostrar rangos fiscales y tasas para el país seleccionado
    - Mostrar fecha de última consulta
    - Separar visualmente de los resultados de cálculo
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7_
  
  - [ ] 8.4 Implementar manejo de errores en template
    - Mostrar mensajes de error de validación inline
    - Mostrar mensajes de error de wire adapters
    - Mostrar mensaje de error si cálculo falla
    - _Requirements: 8.2, 8.4_

- [ ] 9. Implementar estilos CSS del LWC
  - [ ] 9.1 Crear estilos para layout y estructura
    - Definir estilos para secciones de inputs, resultados e información
    - Implementar diseño responsivo para desktop y mobile
    - Aplicar espaciado y alineación consistentes
    - _Requirements: 9.5_
  
  - [ ] 9.2 Crear estilos para destacar Salario_Neto
    - Aplicar tamaño de fuente mayor y color destacado
    - Aplicar negrita y separación visual
    - _Requirements: 7.5_
  
  - [ ] 9.3 Crear estilos para mensajes de error
    - Definir color y estilo para mensajes de validación
    - Aplicar iconos de error apropiados
    - _Requirements: 8.2, 8.4_

- [ ] 10. Checkpoint - Validar componente LWC
  - Ensure all tests pass, ask the user if questions arise.

- [ ]* 11. Escribir tests Jest para LWC
  - [ ]* 11.1 Crear archivo calculadoraSalarial.test.js
    - Configurar imports y mocks necesarios
    - Mock wire adapters getTaxBrackets y getLastUpdateTimestamp
    - _Requirements: 9.1, 9.2_
  
  - [ ]* 11.2 Escribir tests de renderizado
    - Test componente renderiza con todos los campos de entrada requeridos
    - Test opciones de dropdowns son correctas
    - Test labels están en español
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 7.6_
  
  - [ ]* 11.3 Escribir tests de validación
    - Test botón calcular deshabilitado cuando campos vacíos
    - Test botón calcular habilitado cuando todos los campos llenos
    - Test error de validación se muestra para salario inválido
    - _Requirements: 8.1, 8.2, 8.3, 8.4_
  
  - [ ]* 11.4 Escribir tests de cálculo
    - Test resultados de cálculo se muestran correctamente
    - Test formateo de moneda es correcto
    - Test sección Información_Rangos se muestra
    - _Requirements: 7.1, 7.2, 11.1, 11.2_
  
  - [ ]* 11.5 Escribir tests de wire adapters
    - Test componente maneja datos de wire adapters correctamente
    - Test componente maneja errores de wire adapters correctamente
    - _Requirements: 10.1, 10.2, 11.4_
  
  - [ ]* 11.6 Escribir property tests para propiedades universales
    - **Property 1: Tax Total Equals Sum of Brackets**
    - **Property 2: Net Salary Calculation Formula**
    - **Property 3: Calculation Result Completeness**
    - **Property 20: Tax Bracket Output Structure**
    - **Property 24: Non-Negative Net Salary**
    - **Property 25: Tax Rate Data Usage**
    - **Valida: Requirements 2.4, 2.5, 2.6, 3.4, 3.5, 3.6, 5.4, 5.5, 10.1, 10.2, 10.5**

- [ ] 12. Crear Salesforce App y componentes de navegación
  - [ ] 12.1 Crear Lightning App
    - Crear archivo `force-app/main/default/applications/Calculadora_Salarial_App.app-meta.xml`
    - Configurar brand, formFactors, navType y uiType
    - Incluir tab Calculadora_Salarial_Tab
    - _Requirements: 9.6_
  
  - [ ] 12.2 Crear Lightning Tab
    - Crear archivo `force-app/main/default/tabs/Calculadora_Salarial_Tab.tab-meta.xml`
    - Configurar label y motif (Calculator icon)
    - Referenciar Lightning Page
    - _Requirements: 9.7_
  
  - [ ] 12.3 Crear Lightning Page para Home
    - Crear archivo `force-app/main/default/flexipages/Calculadora_Salarial_Page.flexipage-meta.xml`
    - Configurar como Home Page
    - Incluir componente calculadoraSalarial en la región principal
    - _Requirements: 9.9_
  
  - [ ] 12.4 Crear Permission Set
    - Crear archivo `force-app/main/default/permissionsets/Calculadora_Salarial_Access.permissionset-meta.xml`
    - Configurar acceso a App, Tab, Custom Metadata Type y Custom Setting
    - _Requirements: 9.8, 9.10_

- [ ] 13. Configurar deployment y documentación
  - [ ] 13.1 Crear package.xml para deployment
    - Incluir todos los componentes: LWC, Apex classes, Custom Metadata, Custom Setting, App, Tab, Permission Set, Lightning Page
    - Configurar versión de API
    - _Requirements: 9.3_
  
  - [ ] 13.2 Actualizar .forceignore si es necesario
    - Excluir archivos de test y configuración local
    - _Requirements: 9.3_
  
  - [ ] 13.3 Crear README con instrucciones de deployment
    - Documentar pasos de deployment a scratch org o sandbox
    - Documentar asignación de Permission Set
    - Documentar configuración inicial de Custom Metadata records
    - _Requirements: 9.3_

- [ ] 14. Checkpoint final - Validación end-to-end
  - Ensure all tests pass, ask the user if questions arise.

- [ ]* 15. Testing de integración en Salesforce org
  - [ ]* 15.1 Deployment a scratch org o sandbox
    - Ejecutar deployment usando SFDX CLI
    - Verificar que todos los componentes se despliegan correctamente
    - _Requirements: 9.3_
  
  - [ ]* 15.2 Validación de acceso y navegación
    - Verificar que App aparece en App Launcher
    - Verificar que Tab es accesible dentro de la App
    - Asignar Permission Set a usuario de prueba
    - Verificar acceso al componente en Home Page
    - _Requirements: 9.6, 9.7, 9.8, 9.9, 9.10_
  
  - [ ]* 15.3 Testing end-to-end de cálculos
    - Test cálculo para Costa Rica Asalariado con salario mensual
    - Test cálculo para Costa Rica Freelance con salario anual
    - Test cálculo para USA Asalariado con salario mensual
    - Test cálculo para USA Freelance con ambos escenarios
    - Verificar que resultados son correctos y bien formateados
    - _Requirements: 2.1, 2.2, 2.5, 3.1, 3.2, 3.5, 4.1, 4.2, 4.3, 5.1, 5.2, 5.4_
  
  - [ ]* 15.4 Testing de validación y manejo de errores
    - Test validación de campos vacíos
    - Test validación de salario inválido
    - Test manejo de errores de wire adapters
    - _Requirements: 8.1, 8.2, 8.3, 8.4_
  
  - [ ]* 15.5 Testing de actualización automática
    - Verificar que checkForUpdates se ejecuta al cargar componente
    - Simular timestamp >24 horas y verificar actualización
    - Verificar que fecha de consulta se actualiza en Información_Rangos
    - _Requirements: 12.1, 12.2, 12.3, 12.5_
  
  - [ ]* 15.6 Testing de responsividad
    - Verificar renderizado correcto en desktop
    - Verificar renderizado correcto en mobile
    - Verificar que todos los elementos son accesibles y usables
    - _Requirements: 9.5_

## Notes

- Las tareas marcadas con `*` son opcionales y pueden omitirse para un MVP más rápido
- Cada tarea referencia requisitos específicos para trazabilidad
- Los checkpoints aseguran validación incremental del progreso
- Los property tests validan propiedades universales de corrección
- Los unit tests validan ejemplos específicos y casos límite
- La implementación sigue el orden: datos → backend → frontend → integración
- Todos los labels y mensajes deben estar en español
- El componente debe ser responsivo y funcionar en desktop y mobile
- Los cálculos fiscales deben usar datos de Custom Metadata Types
- La actualización automática debe ejecutarse máximo una vez al día
