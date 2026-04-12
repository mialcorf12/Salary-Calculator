# Design Document: Calculadora Salarial LWC

## Overview

La Calculadora Salarial es un Lightning Web Component (LWC) que permite a los usuarios calcular su salario neto después de deducciones fiscales y de seguridad social. El componente soporta cálculos para dos países (Costa Rica y Estados Unidos) con diferentes modalidades de empleo (Asalariado y Freelance).

El sistema está diseñado con una arquitectura modular que separa la lógica de cálculo, la gestión de datos fiscales y la presentación de la interfaz de usuario. Los rangos fiscales y tasas impositivas se almacenan en Custom Metadata Types para facilitar su actualización y mantenimiento sin necesidad de modificar código.

### Key Design Decisions

1. **Custom Metadata Types para Rangos Fiscales**: Utilizamos Custom Metadata Types en lugar de Custom Objects para almacenar los rangos fiscales porque son deployables, versionables y no consumen límites de almacenamiento de datos.

2. **Cálculos del Lado del Cliente**: Los cálculos se realizan en JavaScript del lado del cliente para proporcionar una experiencia de usuario rápida y responsiva, sin necesidad de llamadas al servidor para cada cálculo.

3. **Actualización Automática Diaria**: Implementamos un mecanismo de actualización automática que verifica una vez al día si los datos fiscales necesitan actualizarse, utilizando Custom Settings para almacenar el timestamp de la última actualización.

4. **Arquitectura de Componentes Separados**: El LWC principal delega responsabilidades a clases Apex especializadas para cálculos fiscales, permitiendo testing unitario y reutilización de lógica.

## Architecture

### Component Structure

```
calculadoraSalarial (LWC)
├── calculadoraSalarial.html (Template)
├── calculadoraSalarial.js (Controller)
├── calculadoraSalarial.css (Styles)
└── calculadoraSalarial.js-meta.xml (Metadata)
```

### Apex Classes

```
SalaryCalculatorController (Apex Controller)
├── getTaxBrackets(country, employmentType)
├── getLastUpdateTimestamp()
└── triggerTaxDataUpdate()

TaxCalculationService (Service Class)
├── calculateCostaRicaEmployee(grossSalary, frequency)
├── calculateCostaRicaFreelance(grossSalary, frequency)
├── calculateUSAEmployee(grossSalary, frequency)
└── calculateUSAFreelance(grossSalary, frequency)

TaxDataUpdateService (Scheduled Service)
├── updateTaxBrackets()
├── shouldUpdate()
└── logUpdateTimestamp()
```

### Data Flow

1. Usuario ingresa parámetros (País, Salario Bruto, Frecuencia, Tipo de Posición)
2. LWC valida los datos de entrada
3. Al cargar el componente, se verifica si han pasado 24 horas desde la última actualización
4. Si es necesario, se ejecuta actualización automática de rangos fiscales
5. LWC solicita rangos fiscales al Apex Controller
6. TaxCalculationService realiza cálculos basados en los parámetros
7. Resultados se formatean y muestran en la UI
8. Información de rangos se muestra en la parte inferior del componente

### Salesforce App Structure

```
Calculadora_Salarial_App (Lightning App)
├── Calculadora_Salarial_Tab (Lightning Tab)
│   └── Calculadora_Salarial_Page (Lightning Page)
│       └── calculadoraSalarial (LWC Component)
└── Calculadora_Salarial_Permission_Set (Permission Set)
    ├── Tab Access: Calculadora_Salarial_Tab
    ├── App Access: Calculadora_Salarial_App
    └── Custom Metadata Access: Tax_Bracket__mdt
```

## Components and Interfaces

### Lightning Web Component: calculadoraSalarial

**Purpose**: Componente principal que maneja la interfaz de usuario y orquesta los cálculos salariales.

**Properties**:
- `country` (String): País seleccionado ("Costa Rica" o "Estados Unidos")
- `grossSalary` (Decimal): Salario bruto ingresado por el usuario
- `paymentFrequency` (String): Frecuencia de pago ("Mensual" o "Anual")
- `employmentType` (String): Tipo de posición ("Asalariado" o "Freelance")
- `calculationResults` (Object): Resultados del cálculo
- `taxBracketInfo` (String): Información de rangos fiscales
- `lastUpdateDate` (Date): Fecha de última actualización de datos fiscales

**Methods**:
- `handleCountryChange(event)`: Maneja cambios en la selección de país
- `handleSalaryChange(event)`: Maneja cambios en el salario bruto
- `handleFrequencyChange(event)`: Maneja cambios en la frecuencia de pago
- `handleEmploymentTypeChange(event)`: Maneja cambios en el tipo de posición
- `calculateSalary()`: Ejecuta el cálculo salarial
- `validateInputs()`: Valida los datos de entrada
- `formatCurrency(amount)`: Formatea valores monetarios
- `loadTaxBrackets()`: Carga rangos fiscales desde el servidor
- `checkForUpdates()`: Verifica si se necesita actualización de datos

**Wire Adapters**:
- `@wire(getTaxBrackets, { country: '$country', employmentType: '$employmentType' })`
- `@wire(getLastUpdateTimestamp)`

### Apex Controller: SalaryCalculatorController

**Purpose**: Controlador que expone métodos para el LWC y coordina servicios de backend.

**Methods**:

```apex
@AuraEnabled(cacheable=true)
public static List<TaxBracketWrapper> getTaxBrackets(String country, String employmentType)
```
- Retorna los rangos fiscales para el país y tipo de empleo especificados
- Cacheable para optimizar performance

```apex
@AuraEnabled(cacheable=true)
public static DateTime getLastUpdateTimestamp()
```
- Retorna el timestamp de la última actualización de datos fiscales

```apex
@AuraEnabled
public static void triggerTaxDataUpdate()
```
- Dispara la actualización de datos fiscales si han pasado más de 24 horas

**Wrapper Classes**:

```apex
public class TaxBracketWrapper {
    @AuraEnabled public String country;
    @AuraEnabled public String employmentType;
    @AuraEnabled public Decimal minIncome;
    @AuraEnabled public Decimal maxIncome;
    @AuraEnabled public Decimal rate;
    @AuraEnabled public String description;
}
```

### Service Class: TaxCalculationService

**Purpose**: Contiene la lógica de negocio para cálculos fiscales de diferentes países y tipos de empleo.

**Methods**:

```apex
public static CalculationResult calculateCostaRicaEmployee(Decimal grossSalary, String frequency)
```
- Calcula deducciones para empleado asalariado en Costa Rica
- Aplica tasas de CCSS para empleados
- Calcula renta usando tramos progresivos:
  - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
  - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente

```apex
public static CalculationResult calculateCostaRicaFreelance(Decimal grossSalary, String frequency)
```
- Calcula deducciones para trabajador independiente en Costa Rica
- Aplica tasas de CCSS para independientes
- Calcula renta usando tramos progresivos:
  - Mensual: 0% hasta ₡929,000 | 10% hasta ₡1,363,000 | 15% hasta ₡2,392,000 | 20% hasta ₡4,783,000 | 25% excedente
  - Anual: 0% hasta ₡11,148,000 | 10% hasta ₡16,356,000 | 15% hasta ₡28,704,000 | 20% hasta ₡57,396,000 | 25% excedente

```apex
public static CalculationResult calculateUSAEmployee(Decimal grossSalary, String frequency)
```
- Calcula deducciones para empleado asalariado en USA (Orlando, Florida)
- Aplica Social Security y Medicare
- Calcula federal income tax
- No aplica state income tax (Florida)

```apex
public static CalculationResult calculateUSAFreelance(Decimal grossSalary, String frequency)
```
- Calcula deducciones para trabajador independiente en USA
- Retorna dos escenarios: 1099 y LLC
- Aplica Self-Employment Tax para 1099
- Aplica tasas corporativas para LLC

**Helper Classes**:

```apex
public class CalculationResult {
    @AuraEnabled public Decimal netSalary;
    @AuraEnabled public Decimal grossSalary;
    @AuraEnabled public Decimal totalDeductions;
    @AuraEnabled public List<DeductionItem> deductions;
    @AuraEnabled public List<TaxBracketDetail> taxBracketDetails;
    
    // Para USA Freelance
    @AuraEnabled public Decimal netSalary1099;
    @AuraEnabled public Decimal netSalaryLLC;
    @AuraEnabled public List<DeductionItem> deductions1099;
    @AuraEnabled public List<DeductionItem> deductionsLLC;
}

public class DeductionItem {
    @AuraEnabled public String name;
    @AuraEnabled public Decimal amount;
    @AuraEnabled public String description;
}

public class TaxBracketDetail {
    @AuraEnabled public Decimal minIncome;
    @AuraEnabled public Decimal maxIncome;
    @AuraEnabled public Decimal rate;
    @AuraEnabled public Decimal taxableAmount;
    @AuraEnabled public Decimal taxAmount;
}
```

### Service Class: TaxDataUpdateService

**Purpose**: Maneja la actualización automática de datos fiscales.

**Methods**:

```apex
public static void updateTaxBrackets()
```
- Actualiza los rangos fiscales desde fuentes externas o configuración
- Actualiza Custom Metadata Types (en desarrollo) o Custom Settings (en producción)
- Registra el timestamp de actualización

```apex
public static Boolean shouldUpdate()
```
- Verifica si han pasado más de 24 horas desde la última actualización
- Lee el timestamp desde Custom Settings

```apex
private static void logUpdateTimestamp()
```
- Registra el timestamp de la última actualización exitosa
- Actualiza Custom Settings con la fecha/hora actual

## Data Models

### Custom Metadata Type: Tax_Bracket__mdt

Almacena los rangos fiscales y tasas impositivas para diferentes países y tipos de empleo.

**Fields**:
- `Country__c` (Text): País ("Costa Rica" o "United States")
- `Employment_Type__c` (Text): Tipo de empleo ("Employee" o "Freelance")
- `Tax_Type__c` (Text): Tipo de impuesto ("Income Tax", "Social Security", "CCSS")
- `Min_Income__c` (Currency): Ingreso mínimo del rango
- `Max_Income__c` (Currency): Ingreso máximo del rango (null para el último rango)
- `Rate__c` (Percent): Tasa impositiva (porcentaje)
- `Description__c` (Text Area): Descripción del rango
- `Effective_Date__c` (Date): Fecha de vigencia
- `Order__c` (Number): Orden de aplicación del rango

**Example Records**:

Costa Rica - Employee - Income Tax (Monthly):
```
Label: CR_Employee_IncomeTax_Monthly_Bracket1
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 0
Max_Income__c: 929000
Rate__c: 0
Description__c: Exento - Menores a ₡929,000 mensuales
Order__c: 1
```

```
Label: CR_Employee_IncomeTax_Monthly_Bracket2
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 929001
Max_Income__c: 1363000
Rate__c: 10
Description__c: 10% sobre el exceso de ₡929,000 mensuales
Order__c: 2
```

```
Label: CR_Employee_IncomeTax_Monthly_Bracket3
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 1363001
Max_Income__c: 2392000
Rate__c: 15
Description__c: 15% sobre el exceso de ₡1,363,000 mensuales
Order__c: 3
```

```
Label: CR_Employee_IncomeTax_Monthly_Bracket4
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 2392001
Max_Income__c: 4783000
Rate__c: 20
Description__c: 20% sobre el exceso de ₡2,392,000 mensuales
Order__c: 4
```

```
Label: CR_Employee_IncomeTax_Monthly_Bracket5
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 4783001
Max_Income__c: null
Rate__c: 25
Description__c: 25% sobre el exceso de ₡4,783,000 mensuales
Order__c: 5
```

Costa Rica - Employee - Income Tax (Annual):
```
Label: CR_Employee_IncomeTax_Annual_Bracket1
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 0
Max_Income__c: 11148000
Rate__c: 0
Description__c: Exento - Menores a ₡11,148,000 anuales
Order__c: 1
```

```
Label: CR_Employee_IncomeTax_Annual_Bracket2
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 11148001
Max_Income__c: 16356000
Rate__c: 10
Description__c: 10% sobre el exceso de ₡11,148,000 anuales
Order__c: 2
```

```
Label: CR_Employee_IncomeTax_Annual_Bracket3
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 16356001
Max_Income__c: 28704000
Rate__c: 15
Description__c: 15% sobre el exceso de ₡16,356,000 anuales
Order__c: 3
```

```
Label: CR_Employee_IncomeTax_Annual_Bracket4
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 28704001
Max_Income__c: 57396000
Rate__c: 20
Description__c: 20% sobre el exceso de ₡28,704,000 anuales
Order__c: 4
```

```
Label: CR_Employee_IncomeTax_Annual_Bracket5
Country__c: Costa Rica
Employment_Type__c: Employee
Tax_Type__c: Income Tax
Min_Income__c: 57396001
Max_Income__c: null
Rate__c: 25
Description__c: 25% sobre el exceso de ₡57,396,000 anuales
Order__c: 5
```

### Custom Setting: Tax_Data_Update_Log__c

Almacena el timestamp de la última actualización de datos fiscales.

**Type**: Hierarchy Custom Setting

**Fields**:
- `Last_Update_Timestamp__c` (DateTime): Fecha y hora de la última actualización exitosa
- `Update_Status__c` (Text): Estado de la última actualización ("Success", "Failed")
- `Error_Message__c` (Text Area): Mensaje de error si la actualización falló

### Salesforce App Metadata

**Lightning App**: Calculadora_Salarial_App.app-meta.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomApplication xmlns="http://soap.sforce.com/2006/04/metadata">
    <brand>
        <headerColor>#0070D2</headerColor>
        <logo>Calculadora_Salarial_Logo</logo>
    </brand>
    <formFactors>Small</formFactors>
    <formFactors>Large</formFactors>
    <isNavAutoTempTabsDisabled>false</isNavAutoTempTabsDisabled>
    <isNavPersonalizationDisabled>false</isNavPersonalizationDisabled>
    <label>Calculadora Salarial</label>
    <navType>Standard</navType>
    <tabs>Calculadora_Salarial_Tab</tabs>
    <uiType>Lightning</uiType>
</CustomApplication>
```

**Lightning Tab**: Calculadora_Salarial_Tab.tab-meta.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomTab xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Calculadora Salarial</label>
    <motif>Custom48: Calculator</motif>
    <page>Calculadora_Salarial_Page</page>
</CustomTab>
```

**Permission Set**: Calculadora_Salarial_Access.permissionset-meta.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <applicationVisibilities>
        <application>Calculadora_Salarial_App</application>
        <visible>true</visible>
    </applicationVisibilities>
    <customMetadataTypeAccesses>
        <name>Tax_Bracket__mdt</name>
        <enabled>true</enabled>
    </customMetadataTypeAccesses>
    <customSettingAccesses>
        <name>Tax_Data_Update_Log__c</name>
        <enabled>true</enabled>
    </customSettingAccesses>
    <hasActivationRequired>false</hasActivationRequired>
    <label>Calculadora Salarial Access</label>
    <tabSettings>
        <tab>Calculadora_Salarial_Tab</tab>
        <visibility>Visible</visibility>
    </tabSettings>
</PermissionSet>
```


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property Reflection

After analyzing all acceptance criteria, several redundancies were identified:

- Properties 2.4, 3.4: Both test that total tax equals sum of bracket amounts - consolidated into Property 1
- Properties 2.5, 3.5, 5.4: All test the net salary formula (gross - deductions) - consolidated into Property 2
- Properties 2.6, 3.6, 5.5: All test output structure contains required fields - consolidated into Property 3
- Properties 4.3, 4.5: Both test that USA freelance returns two net salary values - consolidated into Property 4
- Properties 10.1, 10.2: Both test that system uses configured tax rates - consolidated into Property 5
- Properties 11.3, 11.5, 11.6: All test that info section shows country-specific brackets - consolidated into Property 6

### Property 1: Tax Total Equals Sum of Brackets

*For any* salary calculation that produces tax bracket details, the total tax amount should equal the sum of all individual bracket tax amounts.

**Validates: Requirements 2.4, 3.4**

### Property 2: Net Salary Calculation Formula

*For any* salary calculation with gross salary and deductions, the net salary should equal the gross salary minus the sum of all deductions.

**Validates: Requirements 2.5, 3.5, 5.4**

### Property 3: Calculation Result Completeness

*For any* completed salary calculation, the result should contain gross salary, net salary, total deductions, and an itemized list of all deduction components.

**Validates: Requirements 2.6, 3.6, 5.5**

### Property 4: USA Freelance Dual Scenarios

*For any* USA freelance salary calculation, the result should contain two distinct net salary values: one for 1099 classification and one for LLC classification, each with their respective deduction breakdowns.

**Validates: Requirements 4.3, 4.5**

### Property 5: Progressive Tax Bracket Application

*For any* salary calculation using progressive tax brackets, the tax for each bracket should be calculated only on the portion of income that falls within that bracket's range, not on the entire income.

**Validates: Requirements 2.2, 3.2, 10.3**

### Property 6: Positive Input Acceptance

*For any* positive numeric value entered as gross salary, the system should accept the input without displaying validation errors.

**Validates: Requirements 1.5**

### Property 7: Invalid Input Rejection

*For any* zero, negative, or non-numeric value entered as gross salary, the system should reject the input and display a validation error message.

**Validates: Requirements 1.6, 8.2**

### Property 8: Costa Rica Employee CCSS Calculation

*For any* gross salary with country "Costa Rica" and employment type "Asalariado", the CCSS deduction should be calculated using the Costa Rican employee contribution rate applied to the gross salary.

**Validates: Requirements 2.1**

### Property 9: Costa Rica Freelance CCSS Calculation

*For any* gross salary with country "Costa Rica" and employment type "Freelance", the CCSS deduction should be calculated using the Costa Rican independent worker contribution rate applied to the gross salary.

**Validates: Requirements 3.1**

### Property 10: USA Employee Social Security Calculation

*For any* gross salary with country "Estados Unidos" and employment type "Asalariado", the Social Security deduction should be calculated using the US federal Social Security rate, respecting the annual wage base limit.

**Validates: Requirements 5.1**

### Property 11: USA Employee Federal Tax Calculation

*For any* gross salary with country "Estados Unidos" and employment type "Asalariado", the federal income tax should be calculated using US federal progressive tax brackets.

**Validates: Requirements 5.2**

### Property 12: Florida No State Tax

*For any* gross salary with country "Estados Unidos" and employment type "Asalariado", the state income tax should be zero (Florida has no state income tax).

**Validates: Requirements 5.3**

### Property 13: USA Freelance 1099 Tax Calculation

*For any* gross salary with country "Estados Unidos" and employment type "Freelance", the 1099 scenario should calculate self-employment tax (Social Security and Medicare) plus federal income tax.

**Validates: Requirements 4.1**

### Property 14: USA Freelance LLC Tax Calculation

*For any* gross salary with country "Estados Unidos" and employment type "Freelance", the LLC scenario should calculate corporate tax using LLC tax rates.

**Validates: Requirements 4.2**

### Property 15: Monthly to Annual Conversion

*For any* gross salary with payment frequency "Mensual", the system should convert the salary to annual by multiplying by 12 before applying annual tax calculations.

**Validates: Requirements 6.1**

### Property 16: Annual Salary Direct Use

*For any* gross salary with payment frequency "Anual", the system should use the salary value directly without conversion for tax calculations.

**Validates: Requirements 6.2**

### Property 17: Frequency Conversion Round Trip

*For any* gross salary, converting from monthly to annual (multiply by 12) and then back to monthly (divide by 12) should yield the original monthly amount.

**Validates: Requirements 6.1, 6.4**

### Property 18: Output Frequency Matches Input

*For any* salary calculation, the frequency of the displayed results (monthly or annual) should match the payment frequency selected by the user.

**Validates: Requirements 6.3**

### Property 19: Currency Formatting

*For any* calculated monetary value in the results, the formatted output should contain exactly two decimal places and the appropriate currency symbol for the selected country.

**Validates: Requirements 7.2, 10.4**

### Property 20: Tax Bracket Output Structure

*For any* tax bracket in the calculation results, the bracket detail should include minimum income, maximum income, tax rate, and calculated tax amount for that bracket.

**Validates: Requirements 2.3, 3.3, 7.4**

### Property 21: Spanish Labels

*For any* displayed field or label in the component, the text should be in Spanish.

**Validates: Requirements 7.6**

### Property 22: Required Fields Validation

*For any* state where one or more required fields (País, Salario_Bruto, Frecuencia_Pago, Tipo de Posición) are empty, the calculate button should be disabled.

**Validates: Requirements 8.1, 8.3**

### Property 23: Validation Error Specificity

*For any* validation failure, the error message should specifically identify which field or fields failed validation.

**Validates: Requirements 8.4**

### Property 24: Non-Negative Net Salary

*For any* salary calculation, the resulting net salary should be greater than or equal to zero.

**Validates: Requirements 10.5**

### Property 25: Tax Rate Data Usage

*For any* salary calculation, the system should use the tax rates and brackets retrieved from the Custom Metadata Types for the selected country and employment type.

**Validates: Requirements 10.1, 10.2**

### Property 26: Country-Specific Tax Information Display

*For any* selected country, the Información_Rangos section should display the tax brackets, rates, and contribution rates specific to that country.

**Validates: Requirements 11.3, 11.5, 11.6**

### Property 27: Last Update Date Display

*For any* display of the Información_Rangos section, it should include the date when the tax rate information was last updated.

**Validates: Requirements 11.4**

### Property 28: Update Check on Load

*For any* component load event, the system should check the timestamp of the last tax data update.

**Validates: Requirements 12.1**

### Property 29: Update Trigger After 24 Hours

*For any* component load where the last update timestamp is more than 24 hours old, the system should trigger an automatic tax data update.

**Validates: Requirements 12.2**

### Property 30: Update Rate Limiting

*For any* 24-hour period, the automatic tax data update should execute at most once.

**Validates: Requirements 12.3**

### Property 31: Complete Country Update

*For any* automatic tax data update, the system should update tax brackets and rates for all supported countries (Costa Rica and Estados Unidos).

**Validates: Requirements 12.4**

### Property 32: Update Date Refresh

*For any* successful automatic tax data update, the consultation date displayed in the Información_Rangos section should be updated to the current date.

**Validates: Requirements 12.5**

### Property 33: Update Failure Fallback

*For any* failed automatic tax data update, the system should continue using the existing tax rate data without interruption to the user.

**Validates: Requirements 12.6**

### Property 34: Update Timestamp Logging

*For any* successful automatic tax data update, the system should log the timestamp of the update to the Custom Setting.

**Validates: Requirements 12.7**

## Error Handling

### Input Validation Errors

**Error Type**: Invalid Salary Input
- **Trigger**: User enters zero, negative, or non-numeric value in Salario_Bruto field
- **Handling**: Display inline error message below the field: "Por favor ingrese un salario válido mayor a cero"
- **Recovery**: User corrects the input; error message clears on valid input

**Error Type**: Empty Required Fields
- **Trigger**: User attempts to calculate with one or more required fields empty
- **Handling**: Disable calculate button; display message: "Complete todos los campos requeridos"
- **Recovery**: User fills in all required fields; button becomes enabled

### Calculation Errors

**Error Type**: Tax Bracket Data Not Found
- **Trigger**: No tax bracket records found for selected country/employment type combination
- **Handling**: Display error message: "No se encontraron datos fiscales para la configuración seleccionada. Por favor contacte al administrador."
- **Recovery**: Administrator adds missing Custom Metadata Type records

**Error Type**: Calculation Overflow
- **Trigger**: Salary value exceeds maximum supported number
- **Handling**: Display error message: "El salario ingresado excede el límite máximo soportado"
- **Recovery**: User enters a smaller salary value

### Data Update Errors

**Error Type**: Update Service Failure
- **Trigger**: Automatic tax data update fails due to network, permission, or data issues
- **Handling**: Log error to Custom Setting; continue using existing data; display warning: "Los datos fiscales no pudieron actualizarse. Se están usando los datos de la última actualización exitosa."
- **Recovery**: System will retry on next component load after 24 hours

**Error Type**: Custom Setting Access Denied
- **Trigger**: User lacks permission to read Tax_Data_Update_Log__c
- **Handling**: Skip update check; use cached tax data; log warning
- **Recovery**: Administrator assigns proper permissions via Permission Set

### Platform Errors

**Error Type**: Apex Controller Timeout
- **Trigger**: getTaxBrackets call exceeds timeout limit
- **Handling**: Display error message: "Error al cargar datos fiscales. Por favor intente nuevamente."
- **Recovery**: User refreshes component; implement retry logic with exponential backoff

**Error Type**: LWC Rendering Error
- **Trigger**: JavaScript error during component rendering
- **Handling**: Display error boundary message: "Ocurrió un error al cargar el componente. Por favor recargue la página."
- **Recovery**: User refreshes page; error logged to browser console for debugging

### Error Logging Strategy

All errors should be logged with the following information:
- Timestamp
- Error type and message
- User context (if available)
- Input parameters that caused the error
- Stack trace (for unexpected errors)

Critical errors (data update failures, calculation errors) should be logged to a Custom Object for administrator review.

## Testing Strategy

### Dual Testing Approach

The testing strategy employs both unit testing and property-based testing to ensure comprehensive coverage:

- **Unit Tests**: Verify specific examples, edge cases, error conditions, and integration points
- **Property Tests**: Verify universal properties across all inputs through randomized testing
- Both approaches are complementary and necessary for complete validation

### Property-Based Testing Configuration

**Library Selection**: 
- For Apex: Use a custom property-based testing framework or implement generators for test data
- For JavaScript (LWC): Use fast-check library for property-based testing

**Test Configuration**:
- Each property test must run minimum 100 iterations
- Each test must include a comment tag referencing the design property
- Tag format: `// Feature: calculadora-salarial-lwc, Property {number}: {property_text}`

**Example Property Test Structure** (JavaScript with fast-check):

```javascript
import fc from 'fast-check';

// Feature: calculadora-salarial-lwc, Property 2: Net Salary Calculation Formula
test('net salary equals gross minus deductions', () => {
    fc.assert(
        fc.property(
            fc.double({ min: 1, max: 1000000 }), // gross salary
            fc.array(fc.double({ min: 0, max: 10000 })), // deductions
            (grossSalary, deductions) => {
                const totalDeductions = deductions.reduce((sum, d) => sum + d, 0);
                const result = calculateNetSalary(grossSalary, deductions);
                const expected = grossSalary - totalDeductions;
                expect(result).toBeCloseTo(expected, 2);
            }
        ),
        { numRuns: 100 }
    );
});
```

### Unit Testing Strategy

**Apex Test Classes**:

1. **SalaryCalculatorControllerTest**
   - Test getTaxBrackets returns correct records for each country/type combination
   - Test getLastUpdateTimestamp returns correct value
   - Test triggerTaxDataUpdate only executes when needed
   - Test error handling for missing data

2. **TaxCalculationServiceTest**
   - Test Costa Rica employee calculation with specific salary examples
   - Test Costa Rica freelance calculation with specific salary examples
   - Test USA employee calculation with specific salary examples
   - Test USA freelance calculation (both 1099 and LLC) with specific salary examples
   - Test edge cases: minimum salary, maximum salary, boundary values for tax brackets
   - Test rounding behavior
   - Test that net salary is never negative

3. **TaxDataUpdateServiceTest**
   - Test shouldUpdate returns true when >24 hours have passed
   - Test shouldUpdate returns false when <24 hours have passed
   - Test updateTaxBrackets updates all countries
   - Test logUpdateTimestamp records correct timestamp
   - Test error handling when update fails

**LWC Jest Tests**:

1. **calculadoraSalarial.test.js**
   - Test component renders with all required input fields
   - Test dropdown options are correct (countries, frequencies, employment types)
   - Test calculate button is disabled when fields are empty
   - Test calculate button is enabled when all fields are filled
   - Test validation error displays for invalid salary input
   - Test calculation results display correctly
   - Test currency formatting
   - Test Spanish labels are present
   - Test Información_Rangos section displays
   - Test component handles wire adapter data correctly
   - Test component handles wire adapter errors correctly

### Integration Testing

**Salesforce Org Testing**:
- Deploy all components to a scratch org or sandbox
- Verify Salesforce App appears in App Launcher
- Verify Tab is accessible within the App
- Verify Permission Set grants access to Tab and component
- Verify component displays on Home Page
- Test end-to-end calculation flow for all country/type combinations
- Test responsive behavior on desktop and mobile
- Test with different user profiles and permission sets

### Test Data Strategy

**Custom Metadata Type Test Data**:
- Create test records for all tax brackets for Costa Rica and USA
- Include edge case brackets (zero rate, maximum rate)
- Test with missing brackets to verify error handling

**Property Test Generators**:
- Generate random salaries across full range (0 to 10,000,000)
- Generate random combinations of country, frequency, and employment type
- Generate random tax bracket configurations
- Generate edge cases: zero, negative, very large numbers, decimal precision edge cases

### Coverage Goals

- Apex Code Coverage: Minimum 85%
- LWC Code Coverage: Minimum 80%
- Property Tests: All 34 properties must have corresponding property-based tests
- Unit Tests: All edge cases and error conditions must have specific unit tests

### Continuous Testing

- Run all tests on every commit via CI/CD pipeline
- Run property tests with increased iterations (1000+) in nightly builds
- Monitor test execution time and optimize slow tests
- Track flaky tests and investigate root causes

