using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Responses
{
    public class ProductDiscountResponse
    {
        public int Id { get; set; }
        public int ProductId { get; set; }
        public decimal Discount { get; set; }
        public DateTime ValidFrom { get; set; }
        public DateTime ValidTo { get; set; }
        public DateTime CreatedAt { get; set; }
        public decimal TotalSaved { get; set; }
        public decimal OldPrice { get; set; }
        public decimal NewPrice { get; set; }
        public string ProductName { get; set; } = string.Empty;
        public List<AssetResponse> Assets { get; set; } = new List<AssetResponse>();
    }
}
