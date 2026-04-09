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
2. WHEN País is "Costa Rica" AND Tipo de Posición is "Asalariado", THE Calculadora_Salarial SHALL calculate Renta using Costa Rican progressive tax brackets
3. THE Calculadora_Salarial SHALL display each Rango_Fiscal with its corresponding tax amount
4. THE Calculadora_Salarial SHALL display the total Renta as the sum of all Rango_Fiscal amounts
5. THE Calculadora_Salarial SHALL calculate Salario_Neto as Salario_Bruto minus CCSS minus total Renta
6. THE Calculadora_Salarial SHALL display Salario_Neto, CCSS deduction, and itemized Renta breakdown

### Requirement 3: Cálculo para Costa Rica - Freelance

**User Story:** Como Trabajador_Independiente en Costa Rica, quiero calcular mi salario neto con estimaciones de CCSS y renta, para que pueda presupuestar mis obligaciones fiscales.

#### Acceptance Criteria

1. WHEN País is "Costa Rica" AND Tipo de Posición is "Freelance", THE Calculadora_Salarial SHALL estimate CCSS contribution using independent worker rates
2. WHEN País is "Costa Rica" AND Tipo de Posición is "Freelance", THE Calculadora_Salarial SHALL calculate annual Renta using Costa Rican progressive tax brackets
3. THE Calculadora_Salarial SHALL display each Rango_Fiscal with its corresponding annual tax amount
4. THE Calculadora_Salarial SHALL display the total annual Renta as the sum of all Rango_Fiscal amounts
5. THE Calculadora_Salarial SHALL calculate Salario_Neto as Salario_Bruto minus estimated CCSS minus Renta
6. THE Calculadora_Salarial SHALL display Salario_Neto, estimated CCSS, and itemized annual Renta breakdown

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

### Requirement 9: Integración con Salesforce

**User Story:** Como Salesforce Technical Architect, quiero que el componente se integre correctamente con la plataforma Salesforce, para que pueda ser desplegado y utilizado en cualquier página Lightning.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL be implemented as a Lightning Web Component
2. THE Calculadora_Salarial SHALL follow Salesforce LWC best practices and naming conventions
3. THE Calculadora_Salarial SHALL be deployable to Salesforce orgs using standard deployment tools
4. THE Calculadora_Salarial SHALL render correctly in Lightning Experience
5. THE Calculadora_Salarial SHALL be responsive and work on desktop and mobile devices

### Requirement 10: Cálculos Fiscales Precisos

**User Story:** Como Usuario, quiero que los cálculos fiscales sean precisos y actualizados, para que pueda confiar en las estimaciones proporcionadas.

#### Acceptance Criteria

1. THE Calculadora_Salarial SHALL use current tax rates and brackets for Costa Rica
2. THE Calculadora_Salarial SHALL use current federal tax rates and Social Security rates for United States
3. THE Calculadora_Salarial SHALL apply progressive tax brackets correctly, calculating tax only on income within each bracket
4. THE Calculadora_Salarial SHALL round currency values to two decimal places
5. THE Calculadora_Salarial SHALL ensure that Salario_Neto is never negative
