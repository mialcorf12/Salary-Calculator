import { LightningElement, wire, track } from 'lwc';
import getTaxBrackets from '@salesforce/apex/SalaryCalculatorController.getTaxBrackets';
import getLastUpdateTimestamp from '@salesforce/apex/SalaryCalculatorController.getLastUpdateTimestamp';
import triggerTaxDataUpdate from '@salesforce/apex/SalaryCalculatorController.triggerTaxDataUpdate';
import calculateCostaRicaEmployee from '@salesforce/apex/TaxCalculationService.calculateCostaRicaEmployee';
import calculateCostaRicaFreelance from '@salesforce/apex/TaxCalculationService.calculateCostaRicaFreelance';
import calculateUSAEmployee from '@salesforce/apex/TaxCalculationService.calculateUSAEmployee';
import calculateUSAFreelance from '@salesforce/apex/TaxCalculationService.calculateUSAFreelance';

export default class CalculadoraSalarial extends LightningElement {
    // Propiedades de entrada
    @track country = '';
    @track grossSalary = '';
    @track paymentFrequency = '';
    @track employmentType = '';
    
    // Propiedades de resultados
    @track calculationResults = null;
    @track taxBracketInfo = [];
    @track lastUpdateDate = null;
    @track errorMessage = '';
    @track isCalculating = false;
    
    // Opciones para dropdowns
    get countryOptions() {
        return [
            { label: 'Costa Rica', value: 'Costa Rica' },
            { label: 'Estados Unidos', value: 'United States' }
        ];
    }
    
    get frequencyOptions() {
        return [
            { label: 'Mensual', value: 'Mensual' },
            { label: 'Anual', value: 'Anual' }
        ];
    }
    
    get employmentTypeOptions() {
        return [
            { label: 'Asalariado', value: 'Employee' },
            { label: 'Freelance', value: 'Freelance' }
        ];
    }
    
    // Wire adapters
    @wire(getTaxBrackets, { country: '$country', employmentType: '$employmentType' })
    wiredTaxBrackets({ error, data }) {
        if (data) {
            this.taxBracketInfo = data;
            this.errorMessage = '';
        } else if (error) {
            this.errorMessage = 'Error al cargar rangos fiscales: ' + (error.body?.message || error.message);
            this.taxBracketInfo = [];
        }
    }
    
    @wire(getLastUpdateTimestamp)
    wiredLastUpdate({ error, data }) {
        if (data) {
            this.lastUpdateDate = data;
        } else if (error) {
            console.error('Error al obtener fecha de actualización:', error);
        }
    }
    
    // Lifecycle hooks
    connectedCallback() {
        this.checkForUpdates();
    }
    
    // Handlers de eventos
    handleCountryChange(event) {
        this.country = event.detail.value;
        this.calculationResults = null;
    }
    
    handleSalaryChange(event) {
        this.grossSalary = event.detail.value;
    }
    
    handleFrequencyChange(event) {
        this.paymentFrequency = event.detail.value;
    }
    
    handleEmploymentTypeChange(event) {
        this.employmentType = event.detail.value;
    }
    
    // Validación de entradas
    get isCalculateDisabled() {
        return !this.country || !this.grossSalary || !this.paymentFrequency || !this.employmentType || this.isCalculating;
    }
    
    validateInputs() {
        const salary = parseFloat(this.grossSalary);
        
        if (isNaN(salary) || salary <= 0) {
            this.errorMessage = 'Por favor ingrese un salario válido mayor a cero';
            return false;
        }
        
        if (!this.country || !this.paymentFrequency || !this.employmentType) {
            this.errorMessage = 'Complete todos los campos requeridos';
            return false;
        }
        
        this.errorMessage = '';
        return true;
    }
    
    // Método principal de cálculo
    async calculateSalary() {
        if (!this.validateInputs()) {
            return;
        }
        
        this.isCalculating = true;
        this.errorMessage = '';
        
        try {
            const salary = parseFloat(this.grossSalary);
            
            // Determinar qué método de cálculo usar
            if (this.country === 'Costa Rica' && this.employmentType === 'Employee') {
                const result = await calculateCostaRicaEmployee({ 
                    grossSalary: salary, 
                    frequency: this.paymentFrequency 
                });
                this.calculationResults = result;
            } else if (this.country === 'Costa Rica' && this.employmentType === 'Freelance') {
                const result = await calculateCostaRicaFreelance({ 
                    grossSalary: salary, 
                    frequency: this.paymentFrequency 
                });
                this.calculationResults = result;
            } else if (this.country === 'United States' && this.employmentType === 'Employee') {
                const result = await calculateUSAEmployee({ 
                    grossSalary: salary, 
                    frequency: this.paymentFrequency 
                });
                this.calculationResults = result;
            } else if (this.country === 'United States' && this.employmentType === 'Freelance') {
                const result = await calculateUSAFreelance({ 
                    grossSalary: salary, 
                    frequency: this.paymentFrequency 
                });
                this.calculationResults = result;
            }
        } catch (error) {
            this.errorMessage = 'Error al calcular salario: ' + (error.body?.message || error.message);
            this.calculationResults = null;
        } finally {
            this.isCalculating = false;
        }
    }
    
    // Verificar actualizaciones automáticas
    async checkForUpdates() {
        try {
            await triggerTaxDataUpdate();
        } catch (error) {
            console.error('Error al verificar actualizaciones:', error);
        }
    }
    
    // Formateo de moneda
    formatCurrency(amount) {
        if (amount === null || amount === undefined) {
            return '';
        }
        
        const currencySymbol = this.country === 'Costa Rica' ? '₡' : '$';
        const formattedAmount = parseFloat(amount).toFixed(2);
        return `${currencySymbol}${formattedAmount.replace(/\B(?=(\d{3})+(?!\d))/g, ',')}`;
    }
    
    // Getters para mostrar resultados
    get hasResults() {
        return this.calculationResults !== null;
    }
    
    get isUSAFreelance() {
        return this.country === 'United States' && this.employmentType === 'Freelance' && this.hasResults;
    }
    
    get isRegularCalculation() {
        return this.hasResults && !this.isUSAFreelance;
    }
    
    get formattedNetSalary() {
        return this.formatCurrency(this.calculationResults?.netSalary);
    }
    
    get formattedGrossSalary() {
        return this.formatCurrency(this.calculationResults?.grossSalary);
    }
    
    get formattedTotalDeductions() {
        return this.formatCurrency(this.calculationResults?.totalDeductions);
    }
    
    get formattedNetSalary1099() {
        return this.formatCurrency(this.calculationResults?.netSalary1099);
    }
    
    get formattedNetSalaryLLC() {
        return this.formatCurrency(this.calculationResults?.netSalaryLLC);
    }
    
    get deductionsList() {
        return this.calculationResults?.deductions || [];
    }
    
    get deductions1099List() {
        return this.calculationResults?.deductions1099 || [];
    }
    
    get deductionsLLCList() {
        return this.calculationResults?.deductionsLLC || [];
    }
    
    get formattedLastUpdateDate() {
        if (!this.lastUpdateDate) {
            return 'No disponible';
        }
        const date = new Date(this.lastUpdateDate);
        return date.toLocaleDateString('es-ES', { 
            year: 'numeric', 
            month: 'long', 
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        });
    }
    
    get taxBracketInfoText() {
        if (!this.taxBracketInfo || this.taxBracketInfo.length === 0) {
            return 'No hay información de rangos fiscales disponible';
        }
        
        let infoText = `Rangos fiscales para ${this.country === 'Costa Rica' ? 'Costa Rica' : 'Estados Unidos'} - `;
        infoText += this.employmentType === 'Employee' ? 'Asalariado' : 'Freelance';
        infoText += '\n\n';
        
        const groupedByTaxType = {};
        this.taxBracketInfo.forEach(bracket => {
            if (!groupedByTaxType[bracket.taxType]) {
                groupedByTaxType[bracket.taxType] = [];
            }
            groupedByTaxType[bracket.taxType].push(bracket);
        });
        
        Object.keys(groupedByTaxType).forEach(taxType => {
            infoText += `${taxType}:\n`;
            groupedByTaxType[taxType].forEach(bracket => {
                infoText += `  ${bracket.description} - Tasa: ${bracket.rate}%\n`;
            });
            infoText += '\n';
        });
        
        return infoText;
    }
}
