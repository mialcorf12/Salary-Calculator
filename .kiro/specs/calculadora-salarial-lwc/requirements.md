# Requirements Document

## Introduction

Este documento define los requisitos para un Lightning Web Component (LWC) que calcula el salario neto después de deducciones fiscales y de seguridad social. El componente soporta cálculos para Costa Rica y Estados Unidos, con diferentes modalidades de empleo (Asalariado y Freelance).

## Glossary

- **Calculadora_Salarial**: El Lightning Web Component que realiza los cálculos salariales
- **Usuario**: Persona que utiliza el componente para calcular salarios
- **Salario_Bruto**: Monto total antes de deducciones fiscales y de seguridad social
- **Salario_Neto**: Monto resultante después de aplicar todas las deducciones
- **CCSS**: Caja Costarricense de Seguro Social - sistema de seguridad social de Costa Rica
- **Renta**: Impuesto sobre la renta aplicable según el país
- **Trabajador_Independiente**: Persona que trabaja como freelance o contratista independiente
- **Empleado_1099**: Clasificación fiscal en Estados Unidos para contratistas independientes
- **LLC**: Limited Liability Company - estructura empresarial en Estados Unidos
- **Rango_Fiscal**: Tramo de ingresos con una tasa impositiva específica
- **Frecuencia_Pago**: Periodicidad del salario (mensual o anual)
- **Salesforce_App**: Aplicación contenedora de Salesforce que agrupa componentes relacionados
- **Tab**: Pestaña de navegación en Salesforce que permite acceder a un componente o página
- **Permission_Set**: Conjunto de permisos que controla el acceso a funcionalidades en Salesforce
- **Home_Page**: Página principal de una aplicación Salesforce donde se pueden visualizar componentes
- **Información_Rangos**: Datos explicativos sobre los rangos salariales y tasas impositivas aplicadas
- **Actualización_Automática**: Proceso que refresca los datos de rangos salariales sin intervención manual

## Requirements

### Requirement 1: Captura de Parámetros de Entrada

**User Story:** Como Usuario, quiero ingresar los parámetros de mi situación laboral, para que el sistema pueda calcular mi salario neto correctamente.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL provide input fields for País, Salario_Bruto, Frecuencia_Pago, and Tipo de Posición
2. WHEN the Usuario selects País, THE Calculadora_Salarial SHALL display options "Costa Rica" and "Estados Unidos"
3. WHEN the Usuario selects Frecuencia_Pago, THE Calculadora_Salarial SHALL display options "Mensual" and "Anual"
4. WHEN the Usuario selects Tipo de Posición, THE Calculadora_Salarial SHALL display options "Asalariado" and "Freelance"
5. THE Calculadora_Salarial SHALL accept Salario_Bruto as a positive numeric value
6. IF Salario_Bruto is zero or negative, THEN THE Calculadora_Salarial SHALL display a validation error message

### Requirement 2: Cálculo para Costa Rica - Asalariado

**User Story:** Como Usuario asalariado en Costa Rica, quiero calcular mi salario neto con deducciones de CCSS y renta, para que pueda planificar mis finanzas personales.

#### Acceptance Criteria

1. WHEN País is "Costa Rica" AND Tipo de Posición is "Asalariado", THE Calculadora_Salarial SHALL calculate CCSS deduction based on Costa Rican employee contribution rates
2. WHEN País is "Costa Rica" AND Tipo de Posición is "Asalariado" AND Frecuencia_Pago is "Mensual", THE Calculadora_Salarial SHALL calculate Renta using the following progressive tax brackets:
   - Menores a ₡929,000 mensuales: Tasa 0%
   - Excedente de ₡929,000 y hasta ₡1,363,000 mensuales: Tasa 10%
   - Excedente de ₡1,363,000 y hasta ₡2,392,000 mensuales: Tasa 15%
   - Excedente de ₡2,392,000 y hasta ₡4,783,000 mensuales: Tasa 20%
   - Excedente de ₡4,783,000 mensuales: Tasa 25%
3. WHEN País is "Costa Rica" AND Tipo de Posición is "Asalariado" AND Frecuencia_Pago is "Anual", THE Calculadora_Salarial SHALL calculate Renta using the following progressive tax brackets:
   - Menores a ₡11,148,000 anuales: Tasa 0%
   - Excedente de ₡11,148,000 y hasta ₡16,356,000 anuales: Tasa 10%
   - Excedente de ₡16,356,000 y hasta ₡28,704,000 anuales: Tasa 15%
   - Excedente de ₡28,704,000 y hasta ₡57,396,000 anuales: Tasa 20%
   - Excedente de ₡57,396,000 anuales: Tasa 25%
4. THE Calculadora_Salarial SHALL display each Rango_Fiscal with its corresponding tax amount
5. THE Calculadora_Salarial SHALL display the total Renta as the sum of all Rango_Fiscal amounts
6. THE Calculadora_Salarial SHALL calculate Salario_Neto as Salario_Bruto minus CCSS minus total Renta
7. THE Calculadora_Salarial SHALL display Salario_Neto, CCSS deduction, and itemized Renta breakdown

### Requirement 3: Cálculo para Costa Rica - Freelance

**User Story:** Como Trabajador_Independiente en Costa Rica, quiero calcular mi salario neto con estimaciones de CCSS y renta, para que pueda presupuestar mis obligaciones fiscales.

#### Acceptance Criteria

1. WHEN País is "Costa Rica" AND Tipo de Posición is "Freelance", THE Calculadora_Salarial SHALL estimate CCSS contribution using independent worker rates
2. WHEN País is "Costa Rica" AND Tipo de Posición is "Freelance" AND Frecuencia_Pago is "Mensual", THE Calculadora_Salarial SHALL calculate Renta using the following progressive tax brackets:
   - Menores a ₡929,000 mensuales: Tasa 0%
   - Excedente de ₡929,000 y hasta ₡1,363,000 mensuales: Tasa 10%
   - Excedente de ₡1,363,000 y hasta ₡2,392,000 mensuales: Tasa 15%
   - Excedente de ₡2,392,000 y hasta ₡4,783,000 mensuales: Tasa 20%
   - Excedente de ₡4,783,000 mensuales: Tasa 25%
3. WHEN País is "Costa Rica" AND Tipo de Posición is "Freelance" AND Frecuencia_Pago is "Anual", THE Calculadora_Salarial SHALL calculate Renta using the following progressive tax brackets:
   - Menores a ₡11,148,000 anuales: Tasa 0%
   - Excedente de ₡11,148,000 y hasta ₡16,356,000 anuales: Tasa 10%
   - Excedente de ₡16,356,000 y hasta ₡28,704,000 anuales: Tasa 15%
   - Excedente de ₡28,704,000 y hasta ₡57,396,000 anuales: Tasa 20%
   - Excedente de ₡57,396,000 anuales: Tasa 25%
4. THE Calculadora_Salarial SHALL display each Rango_Fiscal with its corresponding tax amount
5. THE Calculadora_Salarial SHALL display the total Renta as the sum of all Rango_Fiscal amounts
6. THE Calculadora_Salarial SHALL calculate Salario_Neto as Salario_Bruto minus estimated CCSS minus Renta
7. THE Calculadora_Salarial SHALL display Salario_Neto, estimated CCSS, and itemized Renta breakdown

### Requirement 4: Cálculo para Estados Unidos - Freelance

**User Story:** Como Trabajador_Independiente en Estados Unidos, quiero comparar las obligaciones fiscales entre clasificación 1099 y LLC, para que pueda tomar decisiones informadas sobre mi estructura de negocio.

#### Acceptance Criteria

1. WHEN País is "Estados Unidos" AND Tipo de Posición is "Freelance", THE Calculadora_Salarial SHALL calculate estimated tax for Empleado_1099 classification
2. WHEN País is "Estados Unidos" AND Tipo de Posición is "Freelance", THE Calculadora_Salarial SHALL calculate estimated tax for LLC classification
3. THE Calculadora_Salarial SHALL calculate two separate Salario_Neto values: one for 1099 and one for LLC
4. THE Calculadora_Salarial SHALL display both tax scenarios side by side
5. THE Calculadora_Salarial SHALL display Salario_Neto for both 1099 and LLC classifications

### Requirement 5: Cálculo para Estados Unidos - Asalariado

**User Story:** Como Usuario asalariado en Estados Unidos (Orlando, Florida), quiero calcular mi salario neto con deducciones de seguro social y taxes, para que pueda entender mi compensación real.

#### Acceptance Criteria

1. WHEN País is "Estados Unidos" AND Tipo de Posición is "Asalariado", THE Calculadora_Salarial SHALL calculate Social Security deduction based on US federal rates
2. WHEN País is "Estados Unidos" AND Tipo de Posición is "Asalariado", THE Calculadora_Salarial SHALL calculate federal income tax for Orlando, Florida
3. WHEN País is "Estados Unidos" AND Tipo de Posición is "Asalariado", THE Calculadora_Salarial SHALL apply Florida state tax rules (no state income tax)
4. THE Calculadora_Salarial SHALL calculate Salario_Neto as Salario_Bruto minus Social Security minus federal taxes
5. THE Calculadora_Salarial SHALL display Salario_Neto, Social Security deduction, and estimated federal taxes

### Requirement 6: Conversión de Frecuencia de Pago

**User Story:** Como Usuario, quiero que el sistema maneje correctamente la conversión entre salarios mensuales y anuales, para que los cálculos fiscales sean precisos independientemente de cómo ingrese mi salario.

#### Acceptance Criteria

1. WHEN Frecuencia_Pago is "Mensual", THE Calculadora_Salarial SHALL convert Salario_Bruto to annual amount by multiplying by 12 for tax calculations
2. WHEN Frecuencia_Pago is "Anual", THE Calculadora_Salarial SHALL use Salario_Bruto directly for tax calculations
3. THE Calculadora_Salarial SHALL display results in the same Frecuencia_Pago selected by the Usuario
4. WHEN displaying monthly results from annual calculations, THE Calculadora_Salarial SHALL divide annual amounts by 12

### Requirement 7: Visualización de Resultados

**User Story:** Como Usuario, quiero ver los resultados del cálculo de forma clara y organizada, para que pueda entender fácilmente mi situación salarial.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL display all calculation results in a structured format
2. THE Calculadora_Salarial SHALL format currency values with appropriate decimal places and currency symbols
3. THE Calculadora_Salarial SHALL group related deductions together visually
4. WHEN displaying Rango_Fiscal breakdowns, THE Calculadora_Salarial SHALL show each bracket with its rate and calculated amount
5. THE Calculadora_Salarial SHALL highlight the final Salario_Neto prominently
6. THE Calculadora_Salarial SHALL use clear labels in Spanish for all displayed values

### Requirement 8: Validación de Datos

**User Story:** Como Usuario, quiero que el sistema valide mis entradas, para que pueda corregir errores antes de realizar cálculos.

#### Acceptance Criteria

1. WHEN any required field is empty, THE Calculadora_Salarial SHALL disable the calculate button
2. IF Salario_Bruto contains non-numeric characters, THEN THE Calculadora_Salarial SHALL display an error message
3. THE Calculadora_Salarial SHALL validate that all required fields are populated before performing calculations
4. WHEN validation fails, THE Calculadora_Salarial SHALL display specific error messages indicating which fields need correction

### Requirement 9: Integración con Salesforce App

**User Story:** Como Salesforce Technical Architect, quiero que el componente esté contenido dentro de una Salesforce App con su tab y permisos configurados, para que los usuarios puedan acceder al LWC desde el home page de la aplicación.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL be implemented as a Lightning Web Component
2. THE Calculadora_Salarial SHALL follow Salesforce LWC best practices and naming conventions
3. THE Calculadora_Salarial SHALL be deployable to Salesforce orgs using standard deployment tools
4. THE Calculadora_Salarial SHALL render correctly in Lightning Experience
5. THE Calculadora_Salarial SHALL be responsive and work on desktop and mobile devices
6. THE Salesforce_App SHALL contain the Calculadora_Salarial component
7. THE Salesforce_App SHALL include a Tab that provides navigation to the Calculadora_Salarial
8. THE Salesforce_App SHALL have a Permission_Set configured to grant access to the Tab and component
9. THE Calculadora_Salarial SHALL be displayable on the Home_Page of the Salesforce_App
10. WHEN a user has the Permission_Set assigned, THE Salesforce_App SHALL allow access to the Calculadora_Salarial Tab

### Requirement 10: Cálculos Fiscales Precisos

**User Story:** Como Usuario, quiero que los cálculos fiscales sean precisos y actualizados, para que pueda confiar en las estimaciones proporcionadas.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL use current tax rates and brackets for Costa Rica
2. THE Calculadora_Salarial SHALL use current federal tax rates and Social Security rates for United States
3. THE Calculadora_Salarial SHALL apply progressive tax brackets correctly, calculating tax only on income within each bracket
4. THE Calculadora_Salarial SHALL round currency values to two decimal places
5. THE Calculadora_Salarial SHALL ensure that Salario_Neto is never negative

### Requirement 11: Visualización de Información de Rangos Salariales

**User Story:** Como Usuario, quiero ver información explicativa sobre los rangos salariales aplicados en renta en la parte inferior del componente, para que pueda entender las tasas impositivas utilizadas en el cálculo.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL display an Información_Rangos section at the bottom of the component
2. THE Información_Rangos SHALL be presented in a text box format
3. THE Información_Rangos SHALL include the tax brackets and rates for the selected País
4. THE Información_Rangos SHALL display the date when the tax rate information was last consulted
5. WHEN País is "Costa Rica", THE Información_Rangos SHALL show Costa Rican tax brackets and CCSS rates
6. WHEN País is "Estados Unidos", THE Información_Rangos SHALL show US federal tax brackets and Social Security rates
7. THE Información_Rangos SHALL be clearly labeled and visually separated from the calculation results

### Requirement 12: Actualización Automática de Rangos Salariales

**User Story:** Como Salesforce Technical Architect, quiero que los rangos salariales se actualicen automáticamente una vez al día cuando se usa el LWC, para que los usuarios siempre tengan acceso a información fiscal actualizada sin intervención manual.

#### Acceptance Criteria

1. WHEN the Calculadora_Salarial is loaded, THE Calculadora_Salarial SHALL check the timestamp of the last Actualización_Automática
2. IF more than 24 hours have passed since the last update, THEN THE Calculadora_Salarial SHALL trigger an Actualización_Automática of tax rate data
3. THE Actualización_Automática SHALL execute at most once per day
4. THE Actualización_Automática SHALL update tax brackets and rates for all supported countries
5. THE Actualización_Automática SHALL update the consultation date displayed in the Información_Rangos section
6. IF the Actualización_Automática fails, THEN THE Calculadora_Salarial SHALL continue using the existing tax rate data
7. THE Calculadora_Salarial SHALL log the timestamp of each successful Actualización_Automática
