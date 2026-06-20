using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.SearchObjects
{
    public class FavoriteSearchObject : BaseSearchObject
    {
        public DateTime? DateTimeFrom {  get; set; }
        public DateTime? DateTimeTo { get; set; }
        public int? UserId {  get; set; }
        public int? ProductId { get; set; }
    }
}
