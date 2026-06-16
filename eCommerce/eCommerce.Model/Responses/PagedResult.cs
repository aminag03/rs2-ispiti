using System.Collections.Generic;

namespace eCommerce.Model.Responses
{
    public class PagedResult<T>
    {
        public List<T> Items { get; set; } = new List<T>();
        public int? TotalCount { get; set; }
        public decimal? TotalSavedMoney {  get; set; } // ovo bi trebalo biti u odvojenom Paged Resultu samo za
                                                       // ProductDiscount (kao na 14-02-2026 ispitu), ali sam
                                                       // prekasno vidjela da treba dodati pa nek stoji ovdje,
                                                       // iako nije bas ispravno rjesenje jer ne postuje genericnost
    }
} 
