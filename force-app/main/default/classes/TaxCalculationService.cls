/**
 * @description Servicio para cálculos de impuestos y deducciones salariales
 * Soporta cálculos para Costa Rica y Estados Unidos con diferentes tipos de empleo
 */
public with sharing class TaxCalculationService {
    
    /**
     * @description Clase para almacenar resultados de cálculos salariales
     */
    public class CalculationResult {
        @AuraEnabled public Decimal netSalary { get; set; }
        @AuraEnabled public Decimal grossSalary { get; set; }
        @AuraEnabled public Decimal totalDeductions { get; set; }
        @AuraEnabled public List<DeductionItem> deductions { get; set; }
        @AuraEnabled public List<TaxBracketDetail> taxBracketDetails { get; set; }
        
        // Para USA Freelance - dos escenarios
        @AuraEnabled public Decimal netSalary1099 { get; set; }
        @AuraEnabled public Decimal netSalaryLLC { get; set; }
        @AuraEnabled public List<DeductionItem> deductions1099 { get; set; }
        @AuraEnabled public List<DeductionItem> deductionsLLC { get; set; }
        
        public CalculationResult() {
            this.deductions = new List<DeductionItem>();
            this.taxBracketDetails = new List<TaxBracketDetail>();
            this.deductions1099 = new List<DeductionItem>();
            this.deductionsLLC = new List<DeductionItem>();
        }
    }
    
    /**
     * @description Clase para detalles de deducciones individuales
     */
    public class DeductionItem {
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public Decimal amount { get; set; }
        @AuraEnabled public String description { get; set; }
        
        public DeductionItem(String name, Decimal amount, String description) {
            this.name = name;
            this.amount = amount.setScale(2, RoundingMode.HALF_UP);
            this.description = description;
        }
    }
    
    /**
     * @description Clase para detalles de rangos fiscales aplicados
     */
    public class TaxBracketDetail {
        @AuraEnabled public Decimal minIncome { get; set; }
        @AuraEnabled public Decimal maxIncome { get; set; }
        @AuraEnabled public Decimal rate { get; set; }
        @AuraEnabled public Decimal taxableAmount { get; set; }
        @AuraEnabled public Decimal taxAmount { get; set; }
        
        public TaxBracketDetail(Decimal minIncome, Decimal maxIncome, Decimal rate, Decimal taxableAmount, Decimal taxAmount) {
            this.minIncome = minIncome;
            this.maxIncome = maxIncome;
            this.rate = rate;
            this.taxableAmount = taxableAmount.setScale(2, RoundingMode.HALF_UP);
            this.taxAmount = taxAmount.setScale(2, RoundingMode.HALF_UP);
        }
    }
    
    /**
     * @description Calcula salario neto para empleado asalariado en Costa Rica
     * @param grossSalary Salario bruto
     * @param frequency Frecuencia de pago ('Mensual' o 'Anual')
     * @return CalculationResult con desglose de deducciones
     */
    @AuraEnabled
    public static CalculationResult calculateCostaRicaEmployee(Decimal grossSalary, String frequency) {
        CalculationResult result = new CalculationResult();
        
        // Convertir a salario mensual si es necesario
        Decimal monthlySalary = frequency == 'Anual' ? grossSalary / 12 : grossSalary;
        Decimal annualSalary = frequency == 'Mensual' ? grossSalary * 12 : grossSalary;
        
        result.grossSalary = monthlySalary;
        
        // Calcular CCSS (10.67% para empleados: 9% + 1% + 0.67%)
        Decimal ccssRate = 0.1067;
        Decimal ccssDeduction = monthlySalary * ccssRate;
        result.deductions.add(new DeductionItem('CCSS', ccssDeduction, 'Caja Costarricense de Seguro Social (10.67%)'));
        
        // Calcular renta usando tramos progresivos
        Decimal incomeTax = calculateProgressiveTax(annualSalary, 'Costa Rica', 'Employee');
        Decimal monthlyIncomeTax = incomeTax / 12;
        result.deductions.add(new DeductionItem('Renta', monthlyIncomeTax, 'Impuesto sobre la renta'));
        
        // Calcular total de deducciones y salario neto
        result.totalDeductions = ccssDeduction + monthlyIncomeTax;
        result.netSalary = monthlySalary - result.totalDeductions;
        
        // Asegurar que el salario neto no sea negativo
        if (result.netSalary < 0) {
            result.netSalary = 0;
        }
        
        return result;
    }
    
    /**
     * @description Calcula salario neto para trabajador independiente en Costa Rica
     * @param grossSalary Salario bruto
     * @param frequency Frecuencia de pago ('Mensual' o 'Anual')
     * @return CalculationResult con desglose de deducciones
     */
    @AuraEnabled
    public static CalculationResult calculateCostaRicaFreelance(Decimal grossSalary, String frequency) {
        CalculationResult result = new CalculationResult();
        
        // Convertir a salario mensual si es necesario
        Decimal monthlySalary = frequency == 'Anual' ? grossSalary / 12 : grossSalary;
        Decimal annualSalary = frequency == 'Mensual' ? grossSalary * 12 : grossSalary;
        
        result.grossSalary = monthlySalary;
        
        // Calcular CCSS (12.55% para trabajadores independientes)
        Decimal ccssRate = 0.1255;
        Decimal ccssDeduction = monthlySalary * ccssRate;
        result.deductions.add(new DeductionItem('CCSS', ccssDeduction, 'Caja Costarricense de Seguro Social (12.55%)'));
        
        // Calcular renta anual usando tramos progresivos
        Decimal incomeTax = calculateProgressiveTax(annualSalary, 'Costa Rica', 'Freelance');
        Decimal monthlyIncomeTax = incomeTax / 12;
        result.deductions.add(new DeductionItem('Renta', monthlyIncomeTax, 'Impuesto sobre la renta anual'));
        
        // Calcular total de deducciones y salario neto
        result.totalDeductions = ccssDeduction + monthlyIncomeTax;
        result.netSalary = monthlySalary - result.totalDeductions;
        
        // Asegurar que el salario neto no sea negativo
        if (result.netSalary < 0) {
            result.netSalary = 0;
        }
        
        return result;
    }
    
    /**
     * @description Calcula salario neto para empleado asalariado en Estados Unidos
     * @param grossSalary Salario bruto
     * @param frequency Frecuencia de pago ('Mensual' o 'Anual')
     * @return CalculationResult con desglose de deducciones
     */
    @AuraEnabled
    public static CalculationResult calculateUSAEmployee(Decimal grossSalary, String frequency) {
        CalculationResult result = new CalculationResult();
        
        // Convertir a salario mensual si es necesario
        Decimal monthlySalary = frequency == 'Anual' ? grossSalary / 12 : grossSalary;
        Decimal annualSalary = frequency == 'Mensual' ? grossSalary * 12 : grossSalary;
        
        result.grossSalary = monthlySalary;
        
        // Calcular Social Security (6.2% hasta el límite anual de $160,200)
        Decimal socialSecurityRate = 0.062;
        Decimal socialSecurityLimit = 160200;
        Decimal socialSecurityBase = Math.min(annualSalary, socialSecurityLimit);
        Decimal socialSecurityDeduction = (socialSecurityBase * socialSecurityRate) / 12;
        result.deductions.add(new DeductionItem('Social Security', socialSecurityDeduction, 'Seguro Social (6.2%)'));
        
        // Calcular Medicare (1.45% sin límite)
        Decimal medicareRate = 0.0145;
        Decimal medicareDeduction = monthlySalary * medicareRate;
        result.deductions.add(new DeductionItem('Medicare', medicareDeduction, 'Medicare (1.45%)'));
        
        // Calcular federal income tax usando tramos progresivos
        Decimal federalTax = calculateProgressiveTax(annualSalary, 'United States', 'Employee');
        Decimal monthlyFederalTax = federalTax / 12;
        result.deductions.add(new DeductionItem('Federal Tax', monthlyFederalTax, 'Impuesto federal sobre la renta'));
        
        // Florida no tiene impuesto estatal sobre la renta
        result.deductions.add(new DeductionItem('State Tax', 0, 'Florida - Sin impuesto estatal'));
        
        // Calcular total de deducciones y salario neto
        result.totalDeductions = socialSecurityDeduction + medicareDeduction + monthlyFederalTax;
        result.netSalary = monthlySalary - result.totalDeductions;
        
        // Asegurar que el salario neto no sea negativo
        if (result.netSalary < 0) {
            result.netSalary = 0;
        }
        
        return result;
    }
    
    /**
     * @description Calcula salario neto para trabajador independiente en Estados Unidos
     * Retorna dos escenarios: 1099 y LLC
     * @param grossSalary Salario bruto
     * @param frequency Frecuencia de pago ('Mensual' o 'Anual')
     * @return CalculationResult con dos escenarios de deducciones
     */
    @AuraEnabled
    public static CalculationResult calculateUSAFreelance(Decimal grossSalary, String frequency) {
        CalculationResult result = new CalculationResult();
        
        // Convertir a salario mensual si es necesario
        Decimal monthlySalary = frequency == 'Anual' ? grossSalary / 12 : grossSalary;
        Decimal annualSalary = frequency == 'Mensual' ? grossSalary * 12 : grossSalary;
        
        result.grossSalary = monthlySalary;
        
        // Escenario 1: 1099 (Self-Employment Tax)
        // Self-Employment Tax = 15.3% (12.4% Social Security + 2.9% Medicare)
        Decimal selfEmploymentRate = 0.153;
        Decimal selfEmploymentTax = (annualSalary * selfEmploymentRate) / 12;
        result.deductions1099.add(new DeductionItem('Self-Employment Tax', selfEmploymentTax, 'Impuesto de trabajo independiente (15.3%)'));
        
        // Federal income tax para 1099
        Decimal federalTax1099 = calculateProgressiveTax(annualSalary, 'United States', 'Freelance');
        Decimal monthlyFederalTax1099 = federalTax1099 / 12;
        result.deductions1099.add(new DeductionItem('Federal Tax', monthlyFederalTax1099, 'Impuesto federal sobre la renta'));
        
        Decimal totalDeductions1099 = selfEmploymentTax + monthlyFederalTax1099;
        result.netSalary1099 = monthlySalary - totalDeductions1099;
        
        // Asegurar que el salario neto no sea negativo
        if (result.netSalary1099 < 0) {
            result.netSalary1099 = 0;
        }
        
        // Escenario 2: LLC (Corporate Tax)
        // LLC Corporate Tax = 21% flat rate
        Decimal llcTaxRate = 0.21;
        Decimal llcTax = (annualSalary * llcTaxRate) / 12;
        result.deductionsLLC.add(new DeductionItem('Corporate Tax', llcTax, 'Impuesto corporativo LLC (21%)'));
        
        result.netSalaryLLC = monthlySalary - llcTax;
        
        // Asegurar que el salario neto no sea negativo
        if (result.netSalaryLLC < 0) {
            result.netSalaryLLC = 0;
        }
        
        return result;
    }
    
    /**
     * @description Calcula impuesto usando tramos progresivos
     * @param annualIncome Ingreso anual
     * @param country País
     * @param employmentType Tipo de empleo
     * @return Impuesto total calculado
     */
    private static Decimal calculateProgressiveTax(Decimal annualIncome, String country, String employmentType) {
        Decimal totalTax = 0;
        
        // Obtener rangos fiscales desde Custom Metadata
        List<Tax_Bracket__mdt> brackets = [
            SELECT Min_Income__c, Max_Income__c, Rate__c, Order__c
            FROM Tax_Bracket__mdt
            WHERE Country__c = :country
            AND Employment_Type__c = :employmentType
            AND Tax_Type__c = 'Income Tax'
            ORDER BY Order__c ASC
        ];
        
        for (Tax_Bracket__mdt bracket : brackets) {
            Decimal minIncome = bracket.Min_Income__c != null ? bracket.Min_Income__c : 0;
            Decimal maxIncome = bracket.Max_Income__c;
            Decimal rate = bracket.Rate__c != null ? bracket.Rate__c / 100 : 0;
            
            if (annualIncome <= minIncome) {
                break;
            }
            
            Decimal taxableAmount = 0;
            if (maxIncome == null) {
                // Último rango sin límite superior
                taxableAmount = annualIncome - minIncome;
            } else if (annualIncome > maxIncome) {
                // Ingreso excede este rango
                taxableAmount = maxIncome - minIncome;
            } else {
                // Ingreso cae dentro de este rango
                taxableAmount = annualIncome - minIncome;
            }
            
            Decimal bracketTax = taxableAmount * rate;
            totalTax += bracketTax;
            
            if (maxIncome != null && annualIncome <= maxIncome) {
                break;
            }
        }
        
        return totalTax.setScale(2, RoundingMode.HALF_UP);
    }
}
