/**
 * @description Controlador Apex para el componente Lightning calculadoraSalarial
 * Expone métodos para obtener rangos fiscales y gestionar actualizaciones
 */
public with sharing class SalaryCalculatorController {
    
    /**
     * @description Clase wrapper para rangos fiscales
     */
    public class TaxBracketWrapper {
        @AuraEnabled public String country { get; set; }
        @AuraEnabled public String employmentType { get; set; }
        @AuraEnabled public String taxType { get; set; }
        @AuraEnabled public Decimal minIncome { get; set; }
        @AuraEnabled public Decimal maxIncome { get; set; }
        @AuraEnabled public Decimal rate { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public Integer order { get; set; }
        
        public TaxBracketWrapper(Tax_Bracket__mdt bracket) {
            this.country = bracket.Country__c;
            this.employmentType = bracket.Employment_Type__c;
            this.taxType = bracket.Tax_Type__c;
            this.minIncome = bracket.Min_Income__c;
            this.maxIncome = bracket.Max_Income__c;
            this.rate = bracket.Rate__c;
            this.description = bracket.Description__c;
            this.order = bracket.Order__c != null ? Integer.valueOf(bracket.Order__c) : 0;
        }
    }
    
    /**
     * @description Obtiene los rangos fiscales para un país y tipo de empleo específicos
     * @param country País seleccionado
     * @param employmentType Tipo de empleo seleccionado
     * @return Lista de rangos fiscales
     */
    @AuraEnabled(cacheable=true)
    public static List<TaxBracketWrapper> getTaxBrackets(String country, String employmentType) {
        try {
            List<TaxBracketWrapper> wrappers = new List<TaxBracketWrapper>();
            
            List<Tax_Bracket__mdt> brackets = [
                SELECT Country__c, Employment_Type__c, Tax_Type__c, 
                       Min_Income__c, Max_Income__c, Rate__c, 
                       Description__c, Order__c
                FROM Tax_Bracket__mdt
                WHERE Country__c = :country
                AND Employment_Type__c = :employmentType
                ORDER BY Tax_Type__c, Order__c ASC
            ];
            
            for (Tax_Bracket__mdt bracket : brackets) {
                wrappers.add(new TaxBracketWrapper(bracket));
            }
            
            return wrappers;
        } catch (Exception e) {
            throw new AuraHandledException('Error al obtener rangos fiscales: ' + e.getMessage());
        }
    }
    
    /**
     * @description Obtiene el timestamp de la última actualización de datos fiscales
     * @return DateTime de la última actualización
     */
    @AuraEnabled(cacheable=true)
    public static DateTime getLastUpdateTimestamp() {
        try {
            Tax_Data_Update_Log__c updateLog = Tax_Data_Update_Log__c.getInstance();
            
            if (updateLog != null && updateLog.Last_Update_Timestamp__c != null) {
                return updateLog.Last_Update_Timestamp__c;
            }
            
            return null;
        } catch (Exception e) {
            throw new AuraHandledException('Error al obtener timestamp de actualización: ' + e.getMessage());
        }
    }
    
    /**
     * @description Dispara la actualización de datos fiscales si han pasado más de 24 horas
     */
    @AuraEnabled
    public static void triggerTaxDataUpdate() {
        try {
            if (TaxDataUpdateService.shouldUpdate()) {
                TaxDataUpdateService.updateTaxBrackets();
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error al actualizar datos fiscales: ' + e.getMessage());
        }
    }
}
